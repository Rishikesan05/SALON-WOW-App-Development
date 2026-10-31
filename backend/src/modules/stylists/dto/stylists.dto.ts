import {
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  Min,
} from 'class-validator';
import { Type } from 'class-transformer';
import { Gender, StylistStatus } from '@prisma/client';

export class CreateStylistDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  name: string;

  @IsEnum(Gender)
  gender: Gender;

  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  title: string;

  @IsString()
  @IsNotEmpty()
  specialization: string;

  @Type(() => Number)
  @IsInt()
  @Min(0)
  experience_years: number;

  @IsOptional()
  @IsEnum(StylistStatus)
  status?: StylistStatus;
}

export class UpdateStylistDto {
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  name?: string;

  @IsOptional()
  @IsEnum(Gender)
  gender?: Gender;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  title?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  specialization?: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  experience_years?: number;

  @IsOptional()
  @IsEnum(StylistStatus)
  status?: StylistStatus;
}

export class StylistsQueryDto {
  @IsOptional()
  @IsEnum(Gender)
  gender?: Gender;

  @IsOptional()
  @IsEnum(StylistStatus)
  status?: StylistStatus;
}

export class AvailabilityQueryDto {
  @Matches(/^\d{4}-\d{2}-\d{2}$/, {
    message: 'date must be in YYYY-MM-DD format',
  })
  date: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(15)
  duration_minutes?: number = 30;
}

export class GenderAvailabilityQueryDto extends AvailabilityQueryDto {
  @IsEnum(Gender)
  gender: Gender;
}
