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

export class AiValidateFaceDto {
  @IsString()
  @IsNotEmpty()
  image_base64: string;

  @IsOptional()
  @IsString()
  mime_type?: string = 'image/jpeg';
}

export class AiTryOnDto {
  @IsString()
  @IsNotEmpty()
  image_base64: string;

  @IsOptional()
  @IsString()
  mime_type?: string = 'image/jpeg';

  @IsString()
  @IsNotEmpty()
  @MaxLength(80)
  style: string;
}
