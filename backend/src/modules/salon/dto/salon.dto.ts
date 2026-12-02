import {
  IsBoolean,
  IsDateString,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  Max,
  MaxLength,
  Min,
} from 'class-validator';
import { Type } from 'class-transformer';

export class UpdateSalonSettingsDto {
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  name?: string;

  @IsOptional()
  @Matches(/^\+94[0-9]{9}$/, {
    message: 'Phone must follow +94XXXXXXXXX format (9 digits after +94)',
  })
  phone?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  address?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(50)
  city?: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @Min(-90)
  @Max(90)
  latitude?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @Min(-180)
  @Max(180)
  longitude?: number;

  @IsOptional()
  @Matches(/^([01][0-9]|2[0-3]):[0-5][0-9](:[0-5][0-9])?$/, {
    message: 'opens_at must be in HH:mm or HH:mm:ss format',
  })
  opens_at?: string;

  @IsOptional()
  @Matches(/^([01][0-9]|2[0-3]):[0-5][0-9](:[0-5][0-9])?$/, {
    message: 'closes_at must be in HH:mm or HH:mm:ss format',
  })
  closes_at?: string;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  @Min(0)
  @Max(5)
  google_rating?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  google_review_count?: number;
}

export class CreateScheduleBlockDto {
  @IsOptional()
  @IsUUID()
  stylist_id?: string | null;

  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  title: string;

  @IsOptional()
  @IsString()
  reason?: string;

  @IsDateString()
  start_time: string;

  @IsDateString()
  end_time: string;

  @IsOptional()
  @IsBoolean()
  is_full_day?: boolean;
}

export class ScheduleBlocksQueryDto {
  @IsOptional()
  @IsDateString()
  from?: string;

  @IsOptional()
  @IsDateString()
  to?: string;

  @IsOptional()
  @IsUUID()
  stylist_id?: string;
}
