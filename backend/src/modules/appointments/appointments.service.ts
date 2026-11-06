import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  AppointmentStatus,
  NotificationType,
  OfferStatus,
  PaymentType,
  Prisma,
  Role,
  ServiceCategory,
  SlotStatus,
  StylistStatus,
} from '@prisma/client';
import { AuthenticatedUser } from '../../common/decorators/current-user.decorator';
import {
  calculateLoyaltyTier,
  isOfferTierEligible,
  timeColumnToMinutesOfDay,
  toColomboDateString,
  toColomboMinutesOfDay,
} from '../../common/helpers/salon-rules.helper';
import { PrismaService } from '../../prisma/prisma.service';
import {
  AppointmentsQueryDto,
  CreateAppointmentDto,
  RejectAppointmentDto,
} from './dto/appointments.dto';

const OFFER_DEFAULT_DURATION_MINUTES = 60;

@Injectable()
export class AppointmentsService {
  constructor(private readonly prisma: PrismaService) {}

  async create(customerId: string, dto: CreateAppointmentDto) {
    const hasService = Boolean(dto.service_id);
    const hasOffer = Boolean(dto.offer_id);
    if (hasService === hasOffer) {
      throw new BadRequestException('Provide exactly one of service_id or offer_id');
    }

    const startTime = new Date(dto.start_time);
    if (Number.isNaN(startTime.getTime())) {
      throw new BadRequestException('Invalid start_time');
    }

    if (toColomboDateString(startTime) !== dto.booking_date) {
      throw new BadRequestException(
        'start_time must fall on the specified booking_date (Asia/Colombo)',
      );
    }

    const paymentType = dto.payment_type ?? PaymentType.CASH;
    const bookingDateObj = new Date(`${dto.booking_date}T00:00:00.000Z`);

    const [customer, salon] = await Promise.all([
      this.prisma.user.findUnique({ where: { user_id: customerId } }),
      this.prisma.salonSettings.findFirst(),
    ]);

    if (!customer) {
      throw new NotFoundException('Customer account not found');
    }
    if (!salon) {
      throw new NotFoundException('Salon settings not initialized');
    }

    let stylistId: string;
    let durationMinutes: number;
    let totalAmount: Prisma.Decimal | number;
    let pointsToAward = 0;
    let pointsCostToDeduct = 0;
    let itemTitle: string;

    if (dto.service_id) {
      if (paymentType === PaymentType.WOW_POINTS) {
        throw new BadRequestException(
          'WOW Points can only be redeemed on offers, not standard services',
        );
      }

      const service = await this.prisma.service.findUnique({
        where: { service_id: dto.service_id },
        include: { stylist: true },
      });

      if (!service || !service.is_active) {
        throw new NotFoundException('Selected service is not available');
      }

      let resolvedStylist = service.stylist;
      if (
        service.category === ServiceCategory.UNISEX ||
        service.category === ServiceCategory.KIDS
      ) {
        const genderMatchedStylist = await this.prisma.stylist.findFirst({
          where: {
            gender: dto.customer_gender,
            status: StylistStatus.ACTIVE,
          },
          orderBy: { experience_years: 'desc' },
        });
        if (genderMatchedStylist) {
          resolvedStylist = genderMatchedStylist;
        }
      }

      if (resolvedStylist.status !== StylistStatus.ACTIVE) {
        throw new BadRequestException('Assigned stylist is currently inactive');
      }

      stylistId = resolvedStylist.stylist_id;
      durationMinutes = service.duration_minutes;
      totalAmount = service.price;
      pointsToAward = service.points_reward;
      itemTitle = service.name;
    } else {
      const offer = await this.prisma.offer.findUnique({
        where: { offer_id: dto.offer_id! },
        include: { stylist: true },
      });

      if (!offer || offer.status !== OfferStatus.ACTIVE) {
        throw new NotFoundException('Selected offer is not available');
      }
      if (offer.valid_until < bookingDateObj) {
        throw new BadRequestException('Selected offer is expired for the chosen booking date');
      }
      if (!isOfferTierEligible(customer.loyalty_tier, offer.target_tier)) {
        throw new ForbiddenException(`This offer requires ${offer.target_tier} membership tier`);
      }
      if (offer.stylist.status !== StylistStatus.ACTIVE) {
        throw new BadRequestException('Assigned stylist for this offer is currently inactive');
      }

      stylistId = offer.stylist_id;
      durationMinutes = OFFER_DEFAULT_DURATION_MINUTES;
      itemTitle = offer.title;

      if (paymentType === PaymentType.WOW_POINTS) {
        pointsCostToDeduct = offer.points_cost;
        totalAmount = 0;
        pointsToAward = 0;
      } else {
        totalAmount = offer.cash_price;
        pointsToAward = 0;
      }
    }

    const endTime = new Date(startTime.getTime() + durationMinutes * 60 * 1000);

    // Validate salon working hours (Asia/Colombo)
    const startMins = toColomboMinutesOfDay(startTime);
    const endMins = toColomboMinutesOfDay(endTime);
    const opensMins = timeColumnToMinutesOfDay(salon.opens_at);
    const closesMins = timeColumnToMinutesOfDay(salon.closes_at);

    if (
      toColomboDateString(endTime) !== dto.booking_date ||
      startMins < opensMins ||
      endMins > closesMins
    ) {
      throw new BadRequestException('Selected time slot falls outside salon operating hours');
    }

    // Validate no schedule blocks overlap (salon-wide or stylist-specific)
    const blockingEntry = await this.prisma.scheduleBlock.findFirst({
      where: {
        start_time: { lt: endTime },
        end_time: { gt: startTime },
        OR: [{ stylist_id: null }, { stylist_id: stylistId }],
      },
    });
    if (blockingEntry) {
      throw new ConflictException(
        `Salon or stylist is unavailable during this time (${blockingEntry.title})`,
      );
    }

    // Execute booking + slot reservation + optional points deduction atomically
    return this.prisma.$transaction(async (tx) => {
      const overlappingAppointment = await tx.appointment.findFirst({
        where: {
          stylist_id: stylistId,
          status: {
            in: [AppointmentStatus.PENDING, AppointmentStatus.CONFIRMED],
          },
          start_time: { lt: endTime },
          end_time: { gt: startTime },
        },
      });

      if (overlappingAppointment) {
        throw new ConflictException(
          'This time slot is already booked for the selected gender/stylist',
        );
      }

      if (pointsCostToDeduct > 0) {
        const deductResult = await tx.user.updateMany({
          where: {
            user_id: customerId,
            loyalty_points: { gte: pointsCostToDeduct },
          },
          data: {
            loyalty_points: { decrement: pointsCostToDeduct },
          },
        });

        if (deductResult.count === 0) {
          throw new BadRequestException(
            `Insufficient WOW Points. ${pointsCostToDeduct} points required.`,
          );
        }

        const updatedUser = await tx.user.findUniqueOrThrow({
          where: { user_id: customerId },
          select: { loyalty_points: true },
        });

        await tx.user.update({
          where: { user_id: customerId },
          data: {
            loyalty_tier: calculateLoyaltyTier(updatedUser.loyalty_points),
          },
        });
      }

      const appointmentId = await this.generateUniqueAppointmentId(tx);

      const created = await tx.appointment.create({
        data: {
          appointment_id: appointmentId,
          customer_id: customerId,
          customer_gender: dto.customer_gender,
          stylist_id: stylistId,
          service_id: dto.service_id ?? null,
          offer_id: dto.offer_id ?? null,
          booking_date: bookingDateObj,
          start_time: startTime,
          end_time: endTime,
          status: AppointmentStatus.PENDING,
          total_amount: totalAmount,
          payment_type: paymentType,
          points_to_award: pointsToAward,
        },
        include: {
          stylist: {
            select: { stylist_id: true, name: true, gender: true, title: true },
          },
          service: {
            select: { service_id: true, name: true, category: true },
          },
          offer: {
            select: { offer_id: true, title: true },
          },
        },
      });

      await tx.timeSlot.updateMany({
        where: {
          stylist_id: stylistId,
          date: bookingDateObj,
          status: SlotStatus.AVAILABLE,
          start_time: { lt: endTime },
          end_time: { gt: startTime },
        },
        data: { status: SlotStatus.BOOKED },
      });

      await tx.notification.create({
        data: {
          user_id: customerId,
          title: 'Booking Request Submitted',
          message: `Your booking ${appointmentId} for ${itemTitle} on ${dto.booking_date} is pending confirmation.`,
          type: NotificationType.BOOKING,
        },
      });

      return created;
    });
  }

  async findMyAppointments(customerId: string, query: AppointmentsQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 10;
    const skip = (page - 1) * limit;

    const where: Prisma.AppointmentWhereInput = {
      customer_id: customerId,
      ...(query.status ? { status: query.status } : {}),
      ...(query.booking_date
        ? { booking_date: new Date(`${query.booking_date}T00:00:00.000Z`) }
        : {}),
    };

    const [items, total] = await Promise.all([
      this.prisma.appointment.findMany({
        where,
        skip,
        take: limit,
        orderBy: { start_time: 'desc' },
        include: {
          stylist: {
            select: { stylist_id: true, name: true, gender: true, title: true },
          },
          service: {
            select: {
              service_id: true,
              name: true,
              category: true,
              duration_minutes: true,
            },
          },
          offer: {
            select: { offer_id: true, title: true },
          },
        },
      }),
      this.prisma.appointment.count({ where }),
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

  async findAll(query: AppointmentsQueryDto) {
    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const skip = (page - 1) * limit;

    const where: Prisma.AppointmentWhereInput = {
      ...(query.status ? { status: query.status } : {}),
      ...(query.stylist_id ? { stylist_id: query.stylist_id } : {}),
      ...(query.customer_gender ? { customer_gender: query.customer_gender } : {}),
      ...(query.booking_date
        ? { booking_date: new Date(`${query.booking_date}T00:00:00.000Z`) }
        : {}),
    };

    const [items, total] = await Promise.all([
      this.prisma.appointment.findMany({
        where,
        skip,
        take: limit,
        orderBy: [{ booking_date: 'desc' }, { start_time: 'asc' }],
        include: {
          customer: {
            select: {
              user_id: true,
              full_name: true,
              phone: true,
              email: true,
              loyalty_tier: true,
            },
          },
          stylist: {
            select: { stylist_id: true, name: true, gender: true, title: true },
          },
          service: {
            select: { service_id: true, name: true, category: true },
          },
          offer: {
            select: { offer_id: true, title: true },
          },
        },
      }),
      this.prisma.appointment.count({ where }),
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

  async findOne(appointmentId: string, user: AuthenticatedUser) {
    const appointment = await this.prisma.appointment.findUnique({
      where: { appointment_id: appointmentId },
      include: {
        customer: {
          select: {
            user_id: true,
            full_name: true,
            phone: true,
            email: true,
            loyalty_tier: true,
          },
        },
        stylist: {
          select: { stylist_id: true, name: true, gender: true, title: true },
        },
        service: true,
        offer: true,
      },
    });

    if (!appointment) {
      throw new NotFoundException('Appointment not found');
    }

    if (user.role !== Role.ADMIN && appointment.customer_id !== user.user_id) {
      throw new ForbiddenException('You can only view your own appointments');
    }

    return appointment;
  }

  async confirm(appointmentId: string) {
    return this.prisma.$transaction(async (tx) => {
      const appointment = await tx.appointment.findUnique({
        where: { appointment_id: appointmentId },
        include: { stylist: true },
      });

      if (!appointment) {
        throw new NotFoundException('Appointment not found');
      }
      if (appointment.status !== AppointmentStatus.PENDING) {
        throw new BadRequestException(
          `Only PENDING appointments can be confirmed (current: ${appointment.status})`,
        );
      }

      const updated = await tx.appointment.update({
        where: { appointment_id: appointmentId },
        data: { status: AppointmentStatus.CONFIRMED },
        include: {
          stylist: { select: { stylist_id: true, name: true, title: true } },
          service: { select: { service_id: true, name: true } },
          offer: { select: { offer_id: true, title: true } },
        },
      });

      await tx.notification.create({
        data: {
          user_id: appointment.customer_id,
          title: 'Booking Confirmed!',
          message: `Appointment ${appointmentId} with ${appointment.stylist.name} has been confirmed.`,
          type: NotificationType.BOOKING,
        },
      });

      return updated;
    });
  }

  async reject(appointmentId: string, dto: RejectAppointmentDto) {
    return this.prisma.$transaction(async (tx) => {
      const appointment = await tx.appointment.findUnique({
        where: { appointment_id: appointmentId },
        include: { offer: true },
      });

      if (!appointment) {
        throw new NotFoundException('Appointment not found');
      }
      if (appointment.status !== AppointmentStatus.PENDING) {
        throw new BadRequestException(
          `Only PENDING appointments can be rejected (current: ${appointment.status})`,
        );
      }

      const updated = await tx.appointment.update({
        where: { appointment_id: appointmentId },
        data: { status: AppointmentStatus.REJECTED },
      });

      // Release previously reserved slots
      await tx.timeSlot.updateMany({
        where: {
          stylist_id: appointment.stylist_id,
          date: appointment.booking_date,
          status: SlotStatus.BOOKED,
          start_time: { lt: appointment.end_time },
          end_time: { gt: appointment.start_time },
        },
        data: { status: SlotStatus.AVAILABLE },
      });

      // Refund redeemed WOW points if this was a points-redeemed offer
      if (appointment.payment_type === PaymentType.WOW_POINTS && appointment.offer) {
        const refundPoints = appointment.offer.points_cost;
        const user = await tx.user.update({
          where: { user_id: appointment.customer_id },
          data: { loyalty_points: { increment: refundPoints } },
          select: { loyalty_points: true },
        });
        await tx.user.update({
          where: { user_id: appointment.customer_id },
          data: { loyalty_tier: calculateLoyaltyTier(user.loyalty_points) },
        });
      }

      await tx.notification.create({
        data: {
          user_id: appointment.customer_id,
          title: 'Booking Request Declined',
          message: dto.reason?.trim()
            ? `Appointment ${appointmentId} was declined: ${dto.reason.trim()}`
            : `Appointment ${appointmentId} could not be accommodated. Please select another time slot.`,
          type: NotificationType.BOOKING,
        },
      });

      return updated;
    });
  }

  async complete(appointmentId: string) {
    return this.prisma.$transaction(async (tx) => {
      const appointment = await tx.appointment.findUnique({
        where: { appointment_id: appointmentId },
      });

      if (!appointment) {
        throw new NotFoundException('Appointment not found');
      }
      if (appointment.status !== AppointmentStatus.CONFIRMED) {
        throw new BadRequestException(
          `Only CONFIRMED appointments can be marked COMPLETED (current: ${appointment.status})`,
        );
      }

      const updated = await tx.appointment.update({
        where: { appointment_id: appointmentId },
        data: { status: AppointmentStatus.COMPLETED },
      });

      const customer = await tx.user.findUniqueOrThrow({
        where: { user_id: appointment.customer_id },
      });

      const nextPoints = customer.loyalty_points + appointment.points_to_award;
      const nextTier = calculateLoyaltyTier(nextPoints);
      const nextAiCredits = Math.min(2, customer.ai_credits + 2);

      await tx.user.update({
        where: { user_id: customer.user_id },
        data: {
          loyalty_points: nextPoints,
          loyalty_tier: nextTier,
          ai_credits: nextAiCredits,
        },
      });

      if (appointment.points_to_award > 0) {
        await tx.notification.create({
          data: {
            user_id: customer.user_id,
            title: `+${appointment.points_to_award} WOW Points Earned!`,
            message: `Thank you for visiting Salon WOW! You earned ${appointment.points_to_award} WOW Points from appointment ${appointmentId}.`,
            type: NotificationType.POINTS,
          },
        });
      }

      return {
        ...updated,
        awarded_points: appointment.points_to_award,
        customer_loyalty_points: nextPoints,
        customer_loyalty_tier: nextTier,
        customer_ai_credits: nextAiCredits,
      };
    });
  }

  async getDashboardSummary() {
    const todayStr = toColomboDateString(new Date());
    const todayDate = new Date(`${todayStr}T00:00:00.000Z`);

    const [todayAppointments, pendingCount, completedRevenueAgg, activeCustomers, activeStylists] =
      await Promise.all([
        this.prisma.appointment.count({
          where: { booking_date: todayDate },
        }),
        this.prisma.appointment.count({
          where: { status: AppointmentStatus.PENDING },
        }),
        this.prisma.appointment.aggregate({
          where: {
            status: AppointmentStatus.COMPLETED,
            payment_type: PaymentType.CASH,
          },
          _sum: { total_amount: true },
          _count: { appointment_id: true },
        }),
        this.prisma.user.count({
          where: { role: Role.CUSTOMER },
        }),
        this.prisma.stylist.count({
          where: { status: StylistStatus.ACTIVE },
        }),
      ]);

    return {
      date: todayStr,
      today_appointments: todayAppointments,
      pending_requests: pendingCount,
      completed_appointments: completedRevenueAgg._count.appointment_id,
      total_cash_revenue_lkr: Number(completedRevenueAgg._sum.total_amount ?? 0),
      total_customers: activeCustomers,
      active_stylists: activeStylists,
    };
  }

  private async generateUniqueAppointmentId(tx: Prisma.TransactionClient): Promise<string> {
    for (let attempt = 0; attempt < 5; attempt++) {
      const code = Math.floor(10000 + Math.random() * 90000);
      const candidate = `WOW-${code}`;
      const exists = await tx.appointment.findUnique({
        where: { appointment_id: candidate },
        select: { appointment_id: true },
      });
      if (!exists) return candidate;
    }
    return `WOW-${Date.now().toString().slice(-6)}`;
  }
}
