import { BadRequestException, ConflictException, ForbiddenException } from '@nestjs/common';
import {
  AppointmentStatus,
  Gender,
  LoyaltyTier,
  OfferStatus,
  OfferTargetTier,
  PaymentType,
  ServiceCategory,
  StylistStatus,
} from '@prisma/client';
import { AppointmentsService } from './appointments.service';

describe('AppointmentsService business rules', () => {
  const salonSettings = {
    salon_id: 'salon-1',
    opens_at: new Date(Date.UTC(1970, 0, 1, 9, 0, 0)),
    closes_at: new Date(Date.UTC(1970, 0, 1, 19, 0, 0)),
  };

  function createMockPrisma() {
    const mockTx = {
      appointment: {
        findFirst: jest.fn().mockResolvedValue(null),
        findUnique: jest.fn().mockResolvedValue(null),
        create: jest.fn(),
        update: jest.fn(),
      },
      user: {
        updateMany: jest.fn(),
        findUniqueOrThrow: jest.fn(),
        update: jest.fn(),
      },
      timeSlot: {
        updateMany: jest.fn(),
      },
      notification: {
        create: jest.fn(),
      },
    };

    const mockPrisma = {
      user: {
        findUnique: jest.fn(),
      },
      salonSettings: {
        findFirst: jest.fn().mockResolvedValue(salonSettings),
      },
      service: {
        findUnique: jest.fn(),
      },
      offer: {
        findUnique: jest.fn(),
      },
      stylist: {
        findFirst: jest.fn(),
      },
      scheduleBlock: {
        findFirst: jest.fn().mockResolvedValue(null),
      },
      $transaction: jest.fn((cb) => cb(mockTx)),
    };

    return { mockPrisma, mockTx };
  }

  it('rejects booking when both service_id and offer_id are missing or both provided', async () => {
    const { mockPrisma } = createMockPrisma();
    const service = new AppointmentsService(mockPrisma as any);

    await expect(
      service.create('cust-1', {
        customer_gender: Gender.MALE,
        booking_date: '2026-12-10',
        start_time: '2026-12-10T10:00:00+05:30',
      }),
    ).rejects.toThrow(BadRequestException);
  });

  it('rejects WOW_POINTS payment on a standard service', async () => {
    const { mockPrisma } = createMockPrisma();
    mockPrisma.user.findUnique.mockResolvedValue({
      user_id: 'cust-1',
      loyalty_tier: LoyaltyTier.GOLD,
      loyalty_points: 500,
    });

    const service = new AppointmentsService(mockPrisma as any);
    await expect(
      service.create('cust-1', {
        service_id: 'svc-1',
        customer_gender: Gender.MALE,
        booking_date: '2026-12-10',
        start_time: '2026-12-10T10:00:00+05:30',
        payment_type: PaymentType.WOW_POINTS,
      }),
    ).rejects.toThrow(BadRequestException);
  });

  it('blocks booking during an admin schedule_block', async () => {
    const { mockPrisma } = createMockPrisma();
    mockPrisma.user.findUnique.mockResolvedValue({
      user_id: 'cust-1',
      loyalty_tier: LoyaltyTier.SILVER,
      loyalty_points: 100,
    });
    mockPrisma.service.findUnique.mockResolvedValue({
      service_id: 'svc-1',
      category: ServiceCategory.MEN,
      name: 'Haircut',
      price: 1200,
      duration_minutes: 30,
      points_reward: 50,
      is_active: true,
      stylist: {
        stylist_id: 'sty-male',
        gender: Gender.MALE,
        status: StylistStatus.ACTIVE,
      },
    });
    mockPrisma.scheduleBlock.findFirst.mockResolvedValue({
      block_id: 'blk-1',
      title: 'Poya Holiday',
    });

    const service = new AppointmentsService(mockPrisma as any);
    await expect(
      service.create('cust-1', {
        service_id: 'svc-1',
        customer_gender: Gender.MALE,
        booking_date: '2026-12-10',
        start_time: '2026-12-10T10:00:00+05:30',
      }),
    ).rejects.toThrow(ConflictException);
  });

  it('prevents lower-tier customer from booking higher-tier offer', async () => {
    const { mockPrisma } = createMockPrisma();
    mockPrisma.user.findUnique.mockResolvedValue({
      user_id: 'cust-1',
      loyalty_tier: LoyaltyTier.SILVER,
      loyalty_points: 100,
    });
    mockPrisma.offer.findUnique.mockResolvedValue({
      offer_id: 'off-1',
      title: 'Gold Glow',
      cash_price: 4800,
      points_cost: 450,
      valid_until: new Date('2026-12-30T00:00:00.000Z'),
      target_tier: OfferTargetTier.GOLD,
      status: OfferStatus.ACTIVE,
      stylist_id: 'sty-female',
      stylist: {
        stylist_id: 'sty-female',
        gender: Gender.FEMALE,
        status: StylistStatus.ACTIVE,
      },
    });

    const service = new AppointmentsService(mockPrisma as any);
    await expect(
      service.create('cust-1', {
        offer_id: 'off-1',
        customer_gender: Gender.FEMALE,
        booking_date: '2026-12-10',
        start_time: '2026-12-10T10:00:00+05:30',
      }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('awards loyalty points, upgrades tier, and caps AI credits at 2 on completion', async () => {
    const { mockPrisma, mockTx } = createMockPrisma();
    mockTx.appointment.findUnique.mockResolvedValue({
      appointment_id: 'WOW-12345',
      customer_id: 'cust-1',
      status: AppointmentStatus.CONFIRMED,
      points_to_award: 150,
    });
    mockTx.appointment.update.mockResolvedValue({
      appointment_id: 'WOW-12345',
      status: AppointmentStatus.COMPLETED,
    });
    mockTx.user.findUniqueOrThrow.mockResolvedValue({
      user_id: 'cust-1',
      loyalty_points: 400,
      ai_credits: 1,
    });

    const service = new AppointmentsService(mockPrisma as any);
    const result = await service.complete('WOW-12345');

    expect(mockTx.user.update).toHaveBeenCalledWith({
      where: { user_id: 'cust-1' },
      data: {
        loyalty_points: 550,
        loyalty_tier: LoyaltyTier.GOLD,
        ai_credits: 2,
      },
    });
    expect(result.customer_loyalty_points).toBe(550);
    expect(result.customer_loyalty_tier).toBe(LoyaltyTier.GOLD);
    expect(result.customer_ai_credits).toBe(2);
  });
});
