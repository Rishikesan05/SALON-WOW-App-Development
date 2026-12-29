import { ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../../prisma/prisma.service';
import { AiService } from './ai.service';

describe('AiService', () => {
  const createService = (env: Record<string, string | undefined> = {}) => {
    const prisma = {
      user: {
        findUniqueOrThrow: jest.fn(),
        updateMany: jest.fn(),
      },
      service: {
        findMany: jest.fn(),
      },
    } as unknown as PrismaService;

    const config = {
      get: jest.fn((key: string) => env[key]),
    } as unknown as ConfigService;

    return { service: new AiService(prisma, config), prisma, config };
  };

  it('returns local-fallback when HAIR_AI_SERVICE_URL is not configured for validateFace', async () => {
    const { service } = createService();
    const result = await service.validateFace({
      image_base64: 'ZmFrZQ==',
      mime_type: 'image/jpeg',
    });
    expect(result).toEqual({
      ok: true,
      reason: null,
      hints: null,
      source: 'local-fallback',
    });
  });

  it('throws ServiceUnavailableException for tryOnStyle when microservice is unconfigured', async () => {
    const { service } = createService();
    await expect(
      service.tryOnStyle('user-1', {
        image_base64: 'ZmFrZQ==',
        style: 'Textured Bob',
      }),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);
  });

  it('returns null from analyzeViaMicroservice when microservice env vars are missing', async () => {
    const { service } = createService();
    const result = await service.analyzeViaMicroservice(
      'user-1',
      { image_base64: 'ZmFrZQ==' },
      [],
    );
    expect(result).toBeNull();
  });
});
