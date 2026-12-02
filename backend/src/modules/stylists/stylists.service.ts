import { Injectable, NotFoundException } from '@nestjs/common';
import { AppointmentStatus, StylistStatus } from '@prisma/client';
import {
  colomboWallTimeToUtc,
  timeColumnToMinutesOfDay,
} from '../../common/helpers/salon-rules.helper';
import { PrismaService } from '../../prisma/prisma.service';
import {
  AvailabilityQueryDto,
  CreateStylistDto,
  GenderAvailabilityQueryDto,
  StylistsQueryDto,
  UpdateStylistDto,
} from './dto/stylists.dto';

export interface ComputedSlot {
  start_time: string;
  end_time: string;
  status: 'AVAILABLE' | 'BOOKED' | 'BLOCKED';
  block_title?: string;
}

@Injectable()
export class StylistsService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(query: StylistsQueryDto) {
    return this.prisma.stylist.findMany({
      where: {
        ...(query.gender ? { gender: query.gender } : {}),
        ...(query.status ? { status: query.status } : {}),
      },
      orderBy: [{ status: 'asc' }, { name: 'asc' }],
    });
  }

  async findOne(stylistId: string) {
    const stylist = await this.prisma.stylist.findUnique({
      where: { stylist_id: stylistId },
      include: {
        services: { where: { is_active: true } },
        offers: true,
      },
    });
    if (!stylist) {
      throw new NotFoundException('Stylist not found');
    }
    return stylist;
  }

  async create(dto: CreateStylistDto) {
    return this.prisma.stylist.create({
      data: {
        name: dto.name.trim(),
        gender: dto.gender,
        title: dto.title.trim(),
        specialization: dto.specialization.trim(),
        experience_years: dto.experience_years,
        status: dto.status ?? StylistStatus.ACTIVE,
      },
    });
  }

  async update(stylistId: string, dto: UpdateStylistDto) {
    const existing = await this.prisma.stylist.findUnique({
      where: { stylist_id: stylistId },
    });
    if (!existing) {
      throw new NotFoundException('Stylist not found');
    }

    return this.prisma.stylist.update({
      where: { stylist_id: stylistId },
      data: {
        ...(dto.name !== undefined && { name: dto.name.trim() }),
        ...(dto.gender !== undefined && { gender: dto.gender }),
        ...(dto.title !== undefined && { title: dto.title.trim() }),
        ...(dto.specialization !== undefined && {
          specialization: dto.specialization.trim(),
        }),
        ...(dto.experience_years !== undefined && {
          experience_years: dto.experience_years,
        }),
        ...(dto.status !== undefined && { status: dto.status }),
      },
    });
  }

  /**
   * Computes real-time availability for a specific stylist on YYYY-MM-DD,
   * accounting for salon working hours, schedule blocks, and active bookings.
   */
  async getStylistAvailability(stylistId: string, query: AvailabilityQueryDto) {
    const stylist = await this.prisma.stylist.findUnique({
      where: { stylist_id: stylistId },
    });
    if (!stylist) {
      throw new NotFoundException('Stylist not found');
    }

    const salon = await this.prisma.salonSettings.findFirst();
    if (!salon) {
      throw new NotFoundException('Salon settings not initialized');
    }

    const durationMins = query.duration_minutes ?? 30;
    const opensMinutes = timeColumnToMinutesOfDay(salon.opens_at);
    const closesMinutes = timeColumnToMinutesOfDay(salon.closes_at);

    const dayStartUtc = colomboWallTimeToUtc(query.date, 0);
    const dayEndUtc = colomboWallTimeToUtc(query.date, 24 * 60);

    const [blocks, appointments] = await Promise.all([
      this.prisma.scheduleBlock.findMany({
        where: {
          start_time: { lt: dayEndUtc },
          end_time: { gt: dayStartUtc },
          OR: [{ stylist_id: null }, { stylist_id: stylistId }],
        },
      }),
      this.prisma.appointment.findMany({
        where: {
          stylist_id: stylistId,
          status: {
            in: [AppointmentStatus.PENDING, AppointmentStatus.CONFIRMED],
          },
          start_time: { lt: dayEndUtc },
          end_time: { gt: dayStartUtc },
        },
        select: { start_time: true, end_time: true },
      }),
    ]);

    const slots: ComputedSlot[] = [];
    const stepMinutes = 30;

    if (stylist.status === StylistStatus.ACTIVE) {
      for (let mins = opensMinutes; mins + durationMins <= closesMinutes; mins += stepMinutes) {
        const slotStart = colomboWallTimeToUtc(query.date, mins);
        const slotEnd = new Date(slotStart.getTime() + durationMins * 60 * 1000);

        const overlappingBlock = blocks.find(
          (b) => b.start_time < slotEnd && b.end_time > slotStart,
        );
        if (overlappingBlock) {
          slots.push({
            start_time: slotStart.toISOString(),
            end_time: slotEnd.toISOString(),
            status: 'BLOCKED',
            block_title: overlappingBlock.title,
          });
          continue;
        }

        const isBooked = appointments.some((a) => a.start_time < slotEnd && a.end_time > slotStart);

        slots.push({
          start_time: slotStart.toISOString(),
          end_time: slotEnd.toISOString(),
          status: isBooked ? 'BOOKED' : 'AVAILABLE',
        });
      }
    }

    return {
      stylist_id: stylist.stylist_id,
      stylist_name: stylist.name,
      stylist_gender: stylist.gender,
      date: query.date,
      duration_minutes: durationMins,
      slots,
    };
  }

  /**
   * 1-Boy + 1-Girl Floor Rule Check:
   * Resolves the active stylist matching the customer's gender and returns available slots.
   */
  async checkGenderAvailability(query: GenderAvailabilityQueryDto) {
    const stylist = await this.prisma.stylist.findFirst({
      where: {
        gender: query.gender,
        status: StylistStatus.ACTIVE,
      },
      orderBy: { experience_years: 'desc' },
    });

    if (!stylist) {
      throw new NotFoundException(`No active ${query.gender.toLowerCase()} stylist available`);
    }

    return this.getStylistAvailability(stylist.stylist_id, query);
  }
}
