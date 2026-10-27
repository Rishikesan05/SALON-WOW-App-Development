import {
  IsEmail,
  IsEnum,
  IsNotEmpty,
  IsOptional,
  IsString,
  IsUrl,
  Matches,
  MaxLength,
  MinLength,
} from 'class-validator';
import { Gender } from '@prisma/client';

export class RegisterDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  full_name: string;

  @Matches(/^\+94[0-9]{9}$/, {
    message: 'Phone must follow +94XXXXXXXXX format (9 digits after +94)',
  })
  phone: string;

  @IsEmail()
  @Matches(/^[^@\s]+@gmail\.com$/i, {
    message: 'Only @gmail.com email addresses are allowed',
  })
  @MaxLength(150)
  email: string;

  @IsString()
  @MinLength(8)
  @MaxLength(72)
  password: string;

  @IsEnum(Gender)
  gender: Gender;

  @IsOptional()
  @IsString()
  @MaxLength(100)
  city_location?: string;

  @IsOptional()
  @IsUrl()
  profile_pic_url?: string;
}

export class LoginDto {
  @IsString()
  @IsNotEmpty()
  identifier: string;

  @IsString()
  @IsNotEmpty()
  password: string;
}

export class RefreshTokenDto {
  @IsString()
  @IsNotEmpty()
  refresh_token: string;
}

export class ResetPasswordDto {
  @IsString()
  @IsNotEmpty()
  identifier: string;

  @IsString()
  @MinLength(8)
  @MaxLength(72)
  new_password: string;
}
