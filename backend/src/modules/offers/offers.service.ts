import { Injectable, NotFoundException } from '@nestjs/common';
import { OfferStatus, OfferTargetTier } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateOfferDto, OffersQueryDto, UpdateOfferDto } from './dto/offers.dto';

@Injectable()
export class OffersService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(query: OffersQueryDto) {
    const todayStart = new Date();
    todayStart.setUTCHours(0, 0, 0, 0);

    return this.prisma.offer.findMany({
      where: {
        ...(query.status
          ? { status: query.status }
          : query.include_expired
            ? {}
            : {
                status: OfferStatus.ACTIVE,
                valid_until: { gte: todayStart },
              }),
        ...(query.target_tier ? { target_tier: query.target_tier } : {}),
      },
      include: {
        stylist: {
          select: {
            stylist_id: true,
            name: true,
            gender: true,
            title: true,
          },
        },
      },
      orderBy: [{ status: 'asc' }, { valid_until: 'asc' }],
    });
  }

  async findOne(offerId: string) {
    const offer = await this.prisma.offer.findUnique({
      where: { offer_id: offerId },
      include: {
        stylist: {
          select: {
            stylist_id: true,
            name: true,
            gender: true,
            title: true,
          },
        },
      },
    });
    if (!offer) {
      throw new NotFoundException('Offer not found');
    }
    return offer;
  }

  async create(dto: CreateOfferDto) {
    const stylist = await this.prisma.stylist.findUnique({
      where: { stylist_id: dto.stylist_id },
    });
    if (!stylist) {
      throw new NotFoundException('Assigned stylist not found');
    }

    return this.prisma.offer.create({
      data: {
        stylist_id: dto.stylist_id,
        title: dto.title.trim(),
        description: dto.description?.trim() ?? null,
        cash_price: dto.cash_price,
        points_cost: dto.points_cost,
        valid_until: new Date(dto.valid_until),
        target_tier: dto.target_tier ?? OfferTargetTier.ALL,
        status: dto.status ?? OfferStatus.ACTIVE,
      },
      include: {
        stylist: {
          select: { stylist_id: true, name: true, gender: true, title: true },
        },
      },
    });
  }

  async update(offerId: string, dto: UpdateOfferDto) {
    const existing = await this.prisma.offer.findUnique({
      where: { offer_id: offerId },
    });
    if (!existing) {
      throw new NotFoundException('Offer not found');
    }

    if (dto.stylist_id) {
      const stylist = await this.prisma.stylist.findUnique({
        where: { stylist_id: dto.stylist_id },
      });
      if (!stylist) {
        throw new NotFoundException('Assigned stylist not found');
      }
    }

    return this.prisma.offer.update({
      where: { offer_id: offerId },
      data: {
        ...(dto.stylist_id !== undefined && { stylist_id: dto.stylist_id }),
        ...(dto.title !== undefined && { title: dto.title.trim() }),
        ...(dto.description !== undefined && {
          description: dto.description ? dto.description.trim() : null,
        }),
        ...(dto.cash_price !== undefined && { cash_price: dto.cash_price }),
        ...(dto.points_cost !== undefined && { points_cost: dto.points_cost }),
        ...(dto.valid_until !== undefined && {
          valid_until: new Date(dto.valid_until),
        }),
        ...(dto.target_tier !== undefined && { target_tier: dto.target_tier }),
        ...(dto.status !== undefined && { status: dto.status }),
      },
      include: {
        stylist: {
          select: { stylist_id: true, name: true, gender: true, title: true },
        },
      },
    });
  }

  async expire(offerId: string) {
    const existing = await this.prisma.offer.findUnique({
      where: { offer_id: offerId },
    });
    if (!existing) {
      throw new NotFoundException('Offer not found');
    }

    return this.prisma.offer.update({
      where: { offer_id: offerId },
      data: { status: OfferStatus.EXPIRED },
    });
  }
}
