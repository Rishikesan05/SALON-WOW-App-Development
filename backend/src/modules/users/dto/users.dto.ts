import {
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUrl,
  MaxLength,
  MinLength,
} from 'class-validator';
import { Gender, LoyaltyTier } from '@prisma/client';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';

export class UpdateProfileDto {
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  full_name?: string;

  @IsOptional()
  @IsEnum(Gender)
  gender?: Gender;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  city_location?: string;

  @IsOptional()
  @IsUrl()
  profile_pic_url?: string | null;
}

export class ChangePasswordDto {
  @IsString()
  @IsNotEmpty()
  current_password: string;

  @IsString()
  @MinLength(8)
  @MaxLength(72)
  new_password: string;
}

export class AdjustLoyaltyDto {
  @IsInt()
  points_delta: number;

  @IsOptional()
  @IsString()
  @MaxLength(200)
  reason?: string;
}

export class UsersQueryDto extends PaginationQueryDto {
  @IsOptional()
  @IsString()
  search?: string;

  @IsOptional()
  @IsEnum(LoyaltyTier)
  loyalty_tier?: LoyaltyTier;
}
