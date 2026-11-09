import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { Role } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { BroadcastNotificationDto, NotificationsQueryDto } from './dto/notifications.dto';

@Injectable()
export class NotificationsService {
  constructor(private readonly prisma: PrismaService) {}

  async findForUser(userId: string, query: NotificationsQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const skip = (page - 1) * limit;

    const where = {
      user_id: userId,
      ...(query.is_read !== undefined ? { is_read: query.is_read } : {}),
    };

    const [items, total, unread_count] = await Promise.all([
      this.prisma.notification.findMany({
        where,
        skip,
        take: limit,
        orderBy: { created_at: 'desc' },
      }),
      this.prisma.notification.count({ where }),
      this.prisma.notification.count({
        where: { user_id: userId, is_read: false },
      }),
    ]);

    return {
      items,
      unread_count,
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async markAsRead(notificationId: string, userId: string) {
    const notification = await this.prisma.notification.findUnique({
      where: { notification_id: notificationId },
    });

    if (!notification) {
      throw new NotFoundException('Notification not found');
    }
    if (notification.user_id !== userId) {
      throw new ForbiddenException('Cannot modify another user notification');
    }

    return this.prisma.notification.update({
      where: { notification_id: notificationId },
      data: { is_read: true },
    });
  }

  async markAllAsRead(userId: string) {
    const result = await this.prisma.notification.updateMany({
      where: { user_id: userId, is_read: false },
      data: { is_read: true },
    });

    return {
      success: true,
      marked_read_count: result.count,
    };
  }

  async broadcast(dto: BroadcastNotificationDto) {
    if (dto.user_id) {
      const user = await this.prisma.user.findUnique({
        where: { user_id: dto.user_id },
      });
      if (!user) {
        throw new NotFoundException('Target user not found');
      }

      const created = await this.prisma.notification.create({
        data: {
          user_id: dto.user_id,
          title: dto.title.trim(),
          message: dto.message.trim(),
          type: dto.type,
        },
      });
      return { sent_count: 1, notification: created };
    }

    const customers = await this.prisma.user.findMany({
      where: { role: Role.CUSTOMER },
      select: { user_id: true },
    });

    if (customers.length === 0) {
      return { sent_count: 0 };
    }

    const result = await this.prisma.notification.createMany({
      data: customers.map((c) => ({
        user_id: c.user_id,
        title: dto.title.trim(),
        message: dto.message.trim(),
        type: dto.type,
      })),
    });

    return { sent_count: result.count };
  }
}
