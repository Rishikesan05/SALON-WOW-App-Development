import {
  IsDateString,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  Min,
} from 'class-validator';
import { Transform, Type } from 'class-transformer';
import { OfferStatus, OfferTargetTier } from '@prisma/client';

export class CreateOfferDto {
  @IsUUID()
  stylist_id: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  title: string;

  @IsOptional()
  @IsString()
  description?: string;

  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  cash_price: number;

  @Type(() => Number)
  @IsInt()
  @Min(0)
  points_cost: number;

  @IsDateString()
  valid_until: string;

  @IsOptional()
  @IsEnum(OfferTargetTier)
  target_tier?: OfferTargetTier;

  @IsOptional()
  @IsEnum(OfferStatus)
  status?: OfferStatus;
}

export class UpdateOfferDto {
  @IsOptional()
  @IsUUID()
  stylist_id?: string;

  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  title?: string;

  @IsOptional()
  @IsString()
  description?: string | null;

  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  cash_price?: number;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  points_cost?: number;

  @IsOptional()
  @IsDateString()
  valid_until?: string;

  @IsOptional()
  @IsEnum(OfferTargetTier)
  target_tier?: OfferTargetTier;

  @IsOptional()
  @IsEnum(OfferStatus)
  status?: OfferStatus;
}

export class OffersQueryDto {
  @IsOptional()
  @IsEnum(OfferStatus)
  status?: OfferStatus;

  @IsOptional()
  @IsEnum(OfferTargetTier)
  target_tier?: OfferTargetTier;

  @IsOptional()
  @Transform(({ value }) => value === 'true')
  include_expired?: boolean;
}
