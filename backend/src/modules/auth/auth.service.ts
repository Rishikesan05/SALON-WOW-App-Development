import {
  ConflictException,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { LoyaltyTier, Role, User } from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import { stripPasswordHash } from '../../common/helpers/salon-rules.helper';
import { PrismaService } from '../../prisma/prisma.service';
import { LoginDto, RefreshTokenDto, RegisterDto, ResetPasswordDto } from './dto/auth.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
  ) {}

  async register(dto: RegisterDto) {
    const normalizedEmail = dto.email.trim().toLowerCase();

    const existing = await this.prisma.user.findFirst({
      where: {
        OR: [{ phone: dto.phone }, { email: normalizedEmail }],
      },
    });

    if (existing) {
      throw new ConflictException(
        'An account with this phone number or Gmail address already exists',
      );
    }

    const passwordHash = await bcrypt.hash(dto.password, 10);

    const user = await this.prisma.user.create({
      data: {
        full_name: dto.full_name.trim(),
        phone: dto.phone,
        email: normalizedEmail,
        password_hash: passwordHash,
        profile_pic_url: dto.profile_pic_url ?? null,
        role: Role.CUSTOMER,
        gender: dto.gender,
        city_location: dto.city_location?.trim() || 'Belihuloya',
        ai_credits: 2,
        loyalty_points: 100,
        loyalty_tier: LoyaltyTier.SILVER,
      },
    });

    return this.buildAuthResponse(user);
  }

  async login(dto: LoginDto) {
    const identifier = dto.identifier.trim();
    const user = await this.findByPhoneOrEmail(identifier);

    if (!user) {
      throw new UnauthorizedException('Invalid credentials');
    }

    const passwordValid = await bcrypt.compare(dto.password, user.password_hash);
    if (!passwordValid) {
      throw new UnauthorizedException('Invalid credentials');
    }

    return this.buildAuthResponse(user);
  }

  async refreshTokens(dto: RefreshTokenDto) {
    let payload: { sub: string; type?: string };
    try {
      payload = await this.jwtService.verifyAsync(dto.refresh_token, {
        secret:
          this.configService.get<string>('JWT_REFRESH_SECRET') ||
          'salon_wow_super_refresh_secret_key_2026',
      });
    } catch {
      throw new UnauthorizedException('Invalid or expired refresh token');
    }

    if (payload.type !== 'refresh') {
      throw new UnauthorizedException('Invalid refresh token');
    }

    const user = await this.prisma.user.findUnique({
      where: { user_id: payload.sub },
    });
    if (!user) {
      throw new UnauthorizedException('User account no longer exists');
    }

    return this.buildAuthResponse(user);
  }

  async resetPassword(dto: ResetPasswordDto) {
    const user = await this.findByPhoneOrEmail(dto.identifier.trim());
    if (!user) {
      throw new NotFoundException('No account matches this phone or Gmail');
    }

    const passwordHash = await bcrypt.hash(dto.new_password, 10);
    await this.prisma.user.update({
      where: { user_id: user.user_id },
      data: { password_hash: passwordHash },
    });

    return {
      success: true,
      message: 'Password updated successfully',
    };
  }

  async getMe(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { user_id: userId },
    });
    if (!user) {
      throw new NotFoundException('User not found');
    }
    return stripPasswordHash(user);
  }

  private async findByPhoneOrEmail(identifier: string): Promise<User | null> {
    if (identifier.includes('@')) {
      return this.prisma.user.findUnique({
        where: { email: identifier.toLowerCase() },
      });
    }
    return this.prisma.user.findUnique({
      where: { phone: identifier },
    });
  }

  private async buildAuthResponse(user: User) {
    const accessSecret =
      this.configService.get<string>('JWT_SECRET') || 'salon_wow_super_secret_jwt_key_2026';
    const refreshSecret =
      this.configService.get<string>('JWT_REFRESH_SECRET') ||
      'salon_wow_super_refresh_secret_key_2026';

    const accessPayload = {
      sub: user.user_id,
      email: user.email,
      role: user.role,
      type: 'access',
    };
    const refreshPayload = {
      sub: user.user_id,
      type: 'refresh',
    };

    const [access_token, refresh_token] = await Promise.all([
      this.jwtService.signAsync(accessPayload, {
        secret: accessSecret,
        expiresIn: this.configService.get<string>('JWT_EXPIRY') || '15m',
      }),
      this.jwtService.signAsync(refreshPayload, {
        secret: refreshSecret,
        expiresIn: this.configService.get<string>('JWT_REFRESH_EXPIRY') || '7d',
      }),
    ]);

    return {
      access_token,
      refresh_token,
      user: stripPasswordHash(user),
    };
  }
}
