import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import {
  CreateScheduleBlockDto,
  ScheduleBlocksQueryDto,
  UpdateSalonSettingsDto,
} from './dto/salon.dto';

@Injectable()
export class SalonService {
  constructor(private readonly prisma: PrismaService) {}

  async getSettings() {
    const settings = await this.prisma.salonSettings.findFirst();
    if (!settings) {
      throw new NotFoundException('Salon settings not initialized');
    }
    return this.formatSettings(settings);
  }

  async updateSettings(dto: UpdateSalonSettingsDto) {
    const existing = await this.prisma.salonSettings.findFirst();
    if (!existing) {
      throw new NotFoundException('Salon settings not initialized');
    }

    const nextOpensAt = dto.opens_at ? this.parseTimeOnly(dto.opens_at) : existing.opens_at;
    const nextClosesAt = dto.closes_at ? this.parseTimeOnly(dto.closes_at) : existing.closes_at;

    if (nextClosesAt.getTime() <= nextOpensAt.getTime()) {
      throw new BadRequestException('closes_at must be later than opens_at');
    }

    const updated = await this.prisma.salonSettings.update({
      where: { salon_id: existing.salon_id },
      data: {
        ...(dto.name !== undefined && { name: dto.name.trim() }),
        ...(dto.phone !== undefined && { phone: dto.phone }),
        ...(dto.address !== undefined && { address: dto.address.trim() }),
        ...(dto.city !== undefined && { city: dto.city.trim() }),
        ...(dto.latitude !== undefined && { latitude: dto.latitude }),
        ...(dto.longitude !== undefined && { longitude: dto.longitude }),
        ...(dto.opens_at !== undefined && { opens_at: nextOpensAt }),
        ...(dto.closes_at !== undefined && { closes_at: nextClosesAt }),
        ...(dto.google_rating !== undefined && {
          google_rating: dto.google_rating,
        }),
        ...(dto.google_review_count !== undefined && {
          google_review_count: dto.google_review_count,
        }),
      },
    });

    return this.formatSettings(updated);
  }

  async getScheduleBlocks(query: ScheduleBlocksQueryDto) {
    const fromDate = query.from ? new Date(query.from) : undefined;
    const toDate = query.to ? new Date(query.to) : undefined;

    return this.prisma.scheduleBlock.findMany({
      where: {
        ...(query.stylist_id ? { stylist_id: query.stylist_id } : {}),
        ...(fromDate ? { end_time: { gte: fromDate } } : {}),
        ...(toDate ? { start_time: { lte: toDate } } : {}),
      },
      include: {
        stylist: {
          select: { stylist_id: true, name: true, gender: true },
        },
      },
      orderBy: { start_time: 'asc' },
    });
  }

  async createScheduleBlock(dto: CreateScheduleBlockDto) {
    const salon = await this.prisma.salonSettings.findFirst();
    if (!salon) {
      throw new NotFoundException('Salon settings not initialized');
    }

    const startTime = new Date(dto.start_time);
    const endTime = new Date(dto.end_time);

    if (Number.isNaN(startTime.getTime()) || Number.isNaN(endTime.getTime())) {
      throw new BadRequestException('Invalid start_time or end_time');
    }
    if (endTime.getTime() <= startTime.getTime()) {
      throw new BadRequestException('end_time must be after start_time');
    }

    if (dto.stylist_id) {
      const stylist = await this.prisma.stylist.findUnique({
        where: { stylist_id: dto.stylist_id },
      });
      if (!stylist) {
        throw new NotFoundException('Stylist not found');
      }
    }

    return this.prisma.scheduleBlock.create({
      data: {
        salon_id: salon.salon_id,
        stylist_id: dto.stylist_id ?? null,
        title: dto.title.trim(),
        reason: dto.reason?.trim() ?? null,
        start_time: startTime,
        end_time: endTime,
        is_full_day: dto.is_full_day ?? false,
      },
      include: {
        stylist: {
          select: { stylist_id: true, name: true, gender: true },
        },
      },
    });
  }

  async removeScheduleBlock(blockId: string) {
    const existing = await this.prisma.scheduleBlock.findUnique({
      where: { block_id: blockId },
    });
    if (!existing) {
      throw new NotFoundException('Schedule block not found');
    }

    await this.prisma.scheduleBlock.delete({
      where: { block_id: blockId },
    });

    return {
      success: true,
      message: 'Schedule block removed',
      block_id: blockId,
    };
  }

  private parseTimeOnly(value: string): Date {
    const parts = value.split(':').map(Number);
    const hours = parts[0] ?? 0;
    const mins = parts[1] ?? 0;
    const secs = parts[2] ?? 0;
    return new Date(Date.UTC(1970, 0, 1, hours, mins, secs, 0));
  }

  private formatTimeOnly(date: Date): string {
    const hh = String(date.getUTCHours()).padStart(2, '0');
    const mm = String(date.getUTCMinutes()).padStart(2, '0');
    return `${hh}:${mm}`;
  }

  private formatSettings(settings: {
    salon_id: string;
    name: string;
    phone: string;
    address: string;
    city: string;
    latitude: unknown;
    longitude: unknown;
    established_year: number;
    currency: string;
    opens_at: Date;
    closes_at: Date;
    google_rating: unknown;
    google_review_count: number;
  }) {
    return {
      ...settings,
      opens_at: this.formatTimeOnly(settings.opens_at),
      closes_at: this.formatTimeOnly(settings.closes_at),
    };
  }
}
