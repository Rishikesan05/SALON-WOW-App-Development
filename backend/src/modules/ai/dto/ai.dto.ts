import { IsEnum, IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';
import { Gender } from '@prisma/client';

export class AiRecommendDto {
  @IsString()
  @IsNotEmpty()
  image_base64: string;

  @IsOptional()
  @IsString()
  mime_type?: string = 'image/jpeg';

  @IsOptional()
  @IsEnum(Gender)
  gender?: Gender;

  @IsOptional()
  @IsString()
  @MaxLength(200)
  preferences?: string;
}
