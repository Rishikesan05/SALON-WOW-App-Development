import { Body, Controller, Post, UseGuards } from '@nestjs/common';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { AiService } from './ai.service';
import { AiRecommendDto, AiTryOnDto, AiValidateFaceDto } from './dto/ai.dto';

@UseGuards(JwtAuthGuard)
@Controller('ai')
export class AiController {
  constructor(private readonly aiService: AiService) {}

  @Post('recommend')
  recommend(@CurrentUser('user_id') userId: string, @Body() dto: AiRecommendDto) {
    return this.aiService.recommendHairstyles(userId, dto);
  }

  @Post('validate-face')
  validateFace(@Body() dto: AiValidateFaceDto) {
    return this.aiService.validateFace(dto);
  }

  @Post('try-on')
  tryOn(@CurrentUser('user_id') userId: string, @Body() dto: AiTryOnDto) {
    return this.aiService.tryOnStyle(userId, dto);
  }
}
