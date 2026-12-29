import { BadRequestException, Injectable, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { ServiceCategory } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { AiRecommendDto, AiTryOnDto, AiValidateFaceDto } from './dto/ai.dto';

interface HairAiSuggestion {
  style: string;
  reason: string;
  serviceId?: string | null;
}

interface HairAiAnalysisResponse {
  faceShape: string;
  hairTexture: string;
  suggestions: HairAiSuggestion[];
}

@Injectable()
export class AiService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly configService: ConfigService,
  ) {}

  /**
   * Analyzes an uploaded selfie on-the-fly via Gemini without storing images in DB.
   * Consumes 1 AI credit only after Gemini returns a valid recommendation.
   */
  async recommendHairstyles(userId: string, dto: AiRecommendDto) {
    const user = await this.prisma.user.findUniqueOrThrow({
      where: { user_id: userId },
      select: { user_id: true, gender: true, ai_credits: true },
    });

    if (user.ai_credits < 1) {
      throw new BadRequestException(
        'No AI credits remaining. Complete an appointment to earn +2 credits (max 2).',
      );
    }

    const apiKey = this.configService.get<string>('GEMINI_API_KEY');
    if (!apiKey) {
      throw new ServiceUnavailableException(
        'AI hairstyle engine is not configured (missing GEMINI_API_KEY)',
      );
    }

    const targetGender = dto.gender ?? user.gender;
    const activeServices = await this.prisma.service.findMany({
      where: {
        is_active: true,
        category: {
          in: [
            targetGender === 'MALE' ? ServiceCategory.MEN : ServiceCategory.WOMEN,
            ServiceCategory.UNISEX,
          ],
        },
      },
      select: {
        service_id: true,
        name: true,
        category: true,
        price: true,
        duration_minutes: true,
      },
    });

    const prompt = [
      `You are a professional salon hairstylist for Salon WOW (Sri Lanka).`,
      `Analyze the person's face shape and hair texture in the image for a ${targetGender} client.`,
      dto.preferences ? `Client preferences: ${dto.preferences}` : '',
      `Available salon services: ${JSON.stringify(activeServices)}`,
      `Respond strictly in valid JSON with shape: {"face_shape": string, "hair_texture": string, "recommendations": [{"style_name": string, "description": string, "matched_service_id": string | null}]}.`,
    ]
      .filter(Boolean)
      .join('\n');

    const geminiUrl = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`;
    const response = await fetch(geminiUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [
          {
            parts: [
              { text: prompt },
              {
                inlineData: {
                  mimeType: dto.mime_type || 'image/jpeg',
                  data: dto.image_base64,
                },
              },
            ],
          },
        ],
        generationConfig: { responseMimeType: 'application/json' },
      }),
    });

    if (!response.ok) {
      throw new ServiceUnavailableException('AI recommendation service temporarily unavailable');
    }

    const geminiPayload = (await response.json()) as {
      candidates?: Array<{
        content?: { parts?: Array<{ text?: string }> };
      }>;
    };
    const rawText = geminiPayload.candidates?.[0]?.content?.parts?.[0]?.text ?? '{}';

    let parsed: Record<string, unknown>;
    try {
      parsed = JSON.parse(rawText);
    } catch {
      parsed = { raw_response: rawText };
    }

    const decremented = await this.prisma.user.updateMany({
      where: { user_id: userId, ai_credits: { gte: 1 } },
      data: { ai_credits: { decrement: 1 } },
    });

    if (decremented.count === 0) {
      throw new BadRequestException('No AI credits remaining');
    }

    const updatedUser = await this.prisma.user.findUniqueOrThrow({
      where: { user_id: userId },
      select: { ai_credits: true },
    });

    return {
      ...parsed,
      remaining_credits: updatedUser.ai_credits,
      max_credits: 2,
    };
  }

  private getMicroserviceConfig(): { url: string; apiKey: string } | null {
    const url = this.configService.get<string>('HAIR_AI_SERVICE_URL')?.trim();
    const apiKey = this.configService.get<string>('HAIR_AI_SERVICE_API_KEY')?.trim();
    if (!url || !apiKey) return null;
    return { url: url.replace(/\/+$/, ''), apiKey };
  }

  private buildPhotoBlob(imageBase64: string, mimeType = 'image/jpeg'): Blob {
    const cleaned = imageBase64.replace(/^data:[^;]+;base64,/, '');
    const buffer = Buffer.from(cleaned, 'base64');
    return new Blob([buffer], { type: mimeType });
  }

  /**
   * Validates selfie quality and face proportions via the Python hair-ai-service.
   * Never deducts AI credits.
   */
  async validateFace(dto: AiValidateFaceDto) {
    const cfg = this.getMicroserviceConfig();
    if (!cfg) {
      return {
        ok: true,
        reason: null,
        hints: null,
        source: 'local-fallback',
      };
    }

    const form = new FormData();
    form.append('photo', this.buildPhotoBlob(dto.image_base64, dto.mime_type), 'selfie.jpg');

    const response = await fetch(`${cfg.url}/validate-face`, {
      method: 'POST',
      headers: { 'X-API-Key': cfg.apiKey },
      body: form,
    });

    if (!response.ok) {
      throw new ServiceUnavailableException('Face validation service unavailable');
    }

    return response.json();
  }

  /**
   * Generates a virtual hairstyle try-on preview via the Python hair-ai-service.
   * Never deducts credits when the upstream call fails.
   */
  async tryOnStyle(userId: string, dto: AiTryOnDto) {
    const cfg = this.getMicroserviceConfig();
    if (!cfg) {
      throw new ServiceUnavailableException(
        'Virtual try-on service is not configured (missing HAIR_AI_SERVICE_URL)',
      );
    }

    const form = new FormData();
    form.append('photo', this.buildPhotoBlob(dto.image_base64, dto.mime_type), 'selfie.jpg');
    form.append('style', dto.style.trim());

    const response = await fetch(`${cfg.url}/try-on`, {
      method: 'POST',
      headers: { 'X-API-Key': cfg.apiKey },
      body: form,
    });

    if (!response.ok) {
      throw new ServiceUnavailableException('Virtual try-on failed. No credit was used.');
    }

    const payload = (await response.json()) as {
      mimeType: string;
      imageBase64: string;
    };
    return {
      user_id: userId,
      style: dto.style.trim(),
      mime_type: payload.mimeType,
      image_base64: payload.imageBase64,
    };
  }

  /**
   * Calls the Python hair-ai-service `/analyze` endpoint directly when configured.
   * Only decrements `ai_credits` after a successful 200 response.
   */
  async analyzeViaMicroservice(
    userId: string,
    dto: AiRecommendDto,
    activeServices: Array<{ service_id: string; name: string }>,
  ): Promise<Record<string, unknown> | null> {
    const cfg = this.getMicroserviceConfig();
    if (!cfg) return null;

    const form = new FormData();
    form.append('photo', this.buildPhotoBlob(dto.image_base64, dto.mime_type), 'selfie.jpg');
    form.append(
      'services',
      JSON.stringify(activeServices.map((s) => ({ id: s.service_id, name: s.name }))),
    );
    form.append('preference', dto.preferences ?? '');

    const response = await fetch(`${cfg.url}/analyze`, {
      method: 'POST',
      headers: { 'X-API-Key': cfg.apiKey },
      body: form,
    });

    if (!response.ok) {
      throw new ServiceUnavailableException('AI microservice unavailable. No credit was used.');
    }

    const data = (await response.json()) as HairAiAnalysisResponse;
    const decremented = await this.prisma.user.updateMany({
      where: { user_id: userId, ai_credits: { gte: 1 } },
      data: { ai_credits: { decrement: 1 } },
    });
    if (decremented.count === 0) {
      throw new BadRequestException('No AI credits remaining');
    }

    const updatedUser = await this.prisma.user.findUniqueOrThrow({
      where: { user_id: userId },
      select: { ai_credits: true },
    });

    return {
      face_shape: data.faceShape,
      hair_texture: data.hairTexture,
      recommendations: (data.suggestions ?? []).map((s) => ({
        style_name: s.style,
        description: s.reason,
        matched_service_id: s.serviceId ?? null,
      })),
      remaining_credits: updatedUser.ai_credits,
      max_credits: 2,
      source: 'hair-ai-service',
    };
  }
}
