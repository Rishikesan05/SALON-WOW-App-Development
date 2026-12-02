import {
  BadRequestException,
  Injectable,
  NotFoundException,
  UnauthorizedException,
} from '@nestjs/common';
import { NotificationType, Prisma, Role } from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import { calculateLoyaltyTier, stripPasswordHash } from '../../common/helpers/salon-rules.helper';
import { PrismaService } from '../../prisma/prisma.service';
import {
  AdjustLoyaltyDto,
  ChangePasswordDto,
  UpdateProfileDto,
  UsersQueryDto,
} from './dto/users.dto';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  async getProfile(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { user_id: userId },
    });
    if (!user) {
      throw new NotFoundException('User not found');
    }
    return stripPasswordHash(user);
  }

  async updateProfile(userId: string, dto: UpdateProfileDto) {
    const user = await this.prisma.user.update({
      where: { user_id: userId },
      data: {
        ...(dto.full_name !== undefined && {
          full_name: dto.full_name.trim(),
        }),
        ...(dto.gender !== undefined && { gender: dto.gender }),
        ...(dto.city_location !== undefined && {
          city_location: dto.city_location.trim(),
        }),
        ...(dto.profile_pic_url !== undefined && {
          profile_pic_url: dto.profile_pic_url,
        }),
      },
    });
    return stripPasswordHash(user);
  }

  async changePassword(userId: string, dto: ChangePasswordDto) {
    const user = await this.prisma.user.findUnique({
      where: { user_id: userId },
    });
    if (!user) {
      throw new NotFoundException('User not found');
    }

    const matches = await bcrypt.compare(dto.current_password, user.password_hash);
    if (!matches) {
      throw new UnauthorizedException('Current password is incorrect');
    }

    const newHash = await bcrypt.hash(dto.new_password, 10);
    await this.prisma.user.update({
      where: { user_id: userId },
      data: { password_hash: newHash },
    });

    return {
      success: true,
      message: 'Password changed successfully',
    };
  }

  /**
   * Consumes 1 AI consultation credit atomically (max balance is 2).
   * Photos and generated recommendations are never persisted in the database.
   */
  async consumeAiCredit(userId: string) {
    const result = await this.prisma.user.updateMany({
      where: {
        user_id: userId,
        ai_credits: { gte: 1 },
      },
      data: {
        ai_credits: { decrement: 1 },
      },
    });

    if (result.count === 0) {
      throw new BadRequestException(
        'No AI credits remaining. Complete an appointment to receive +2 credits (max 2).',
      );
    }

    const updated = await this.prisma.user.findUniqueOrThrow({
      where: { user_id: userId },
      select: { user_id: true, ai_credits: true },
    });

    return {
      user_id: updated.user_id,
      ai_credits: updated.ai_credits,
      max_credits: 2,
    };
  }

  async findAllCustomers(query: UsersQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 10;
    const skip = (page - 1) * limit;

    const where: Prisma.UserWhereInput = {
      role: Role.CUSTOMER,
      ...(query.loyalty_tier ? { loyalty_tier: query.loyalty_tier } : {}),
      ...(query.search
        ? {
            OR: [
              { full_name: { contains: query.search, mode: 'insensitive' } },
              { phone: { contains: query.search } },
              { email: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    const [items, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        skip,
        take: limit,
        orderBy: { full_name: 'asc' },
        select: {
          user_id: true,
          full_name: true,
          phone: true,
          email: true,
          profile_pic_url: true,
          role: true,
          gender: true,
          city_location: true,
          ai_credits: true,
          loyalty_points: true,
          loyalty_tier: true,
          _count: { select: { appointments: true } },
        },
      }),
      this.prisma.user.count({ where }),
    ]);

    return {
      items,
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findCustomerById(userId: string) {
    const user = await this.prisma.user.findUnique({
      where: { user_id: userId },
      include: {
        appointments: {
          orderBy: { created_at: 'desc' },
          take: 10,
          include: {
            stylist: { select: { stylist_id: true, name: true, title: true } },
            service: { select: { service_id: true, name: true } },
            offer: { select: { offer_id: true, title: true } },
          },
        },
      },
    });

    if (!user) {
      throw new NotFoundException('Customer not found');
    }
    return stripPasswordHash(user);
  }

  async adjustLoyaltyPoints(userId: string, dto: AdjustLoyaltyDto) {
    if (dto.points_delta === 0) {
      throw new BadRequestException('points_delta must not be zero');
    }

    return this.prisma.$transaction(async (tx) => {
      const user = await tx.user.findUnique({ where: { user_id: userId } });
      if (!user) {
        throw new NotFoundException('User not found');
      }

      const nextPoints = user.loyalty_points + dto.points_delta;
      if (nextPoints < 0) {
        throw new BadRequestException('Insufficient WOW points balance for this deduction');
      }

      const nextTier = calculateLoyaltyTier(nextPoints);

      const updated = await tx.user.update({
        where: { user_id: userId },
        data: {
          loyalty_points: nextPoints,
          loyalty_tier: nextTier,
        },
      });

      const sign = dto.points_delta > 0 ? '+' : '';
      await tx.notification.create({
        data: {
          user_id: userId,
          title: `${sign}${dto.points_delta} WOW Points`,
          message:
            dto.reason?.trim() ||
            `Your WOW Points balance was updated to ${nextPoints} points (${nextTier} tier).`,
          type: NotificationType.POINTS,
        },
      });

      return stripPasswordHash(updated);
    });
  }
}
