import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service';
import { CreateServiceDto, ServicesQueryDto, UpdateServiceDto } from './dto/services.dto';

@Injectable()
export class ServicesService {
  constructor(private readonly prisma: PrismaService) {}

  async findAll(query: ServicesQueryDto) {
    return this.prisma.service.findMany({
      where: {
        ...(query.category ? { category: query.category } : {}),
        ...(query.stylist_id ? { stylist_id: query.stylist_id } : {}),
        ...(query.is_active !== undefined ? { is_active: query.is_active } : {}),
        ...(query.search
          ? {
              OR: [
                { name: { contains: query.search, mode: 'insensitive' } },
                {
                  description: { contains: query.search, mode: 'insensitive' },
                },
              ],
            }
          : {}),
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
      orderBy: [{ category: 'asc' }, { name: 'asc' }],
    });
  }

  async findOne(serviceId: string) {
    const service = await this.prisma.service.findUnique({
      where: { service_id: serviceId },
      include: {
        stylist: {
          select: {
            stylist_id: true,
            name: true,
            gender: true,
            title: true,
            experience_years: true,
          },
        },
      },
    });
    if (!service) {
      throw new NotFoundException('Service not found');
    }
    return service;
  }

  async create(dto: CreateServiceDto) {
    const stylist = await this.prisma.stylist.findUnique({
      where: { stylist_id: dto.stylist_id },
    });
    if (!stylist) {
      throw new NotFoundException('Assigned stylist not found');
    }

    return this.prisma.service.create({
      data: {
        stylist_id: dto.stylist_id,
        category: dto.category,
        name: dto.name.trim(),
        description: dto.description?.trim() ?? null,
        price: dto.price,
        duration_minutes: dto.duration_minutes,
        points_reward: dto.points_reward ?? 50,
        is_active: dto.is_active ?? true,
      },
      include: {
        stylist: {
          select: { stylist_id: true, name: true, gender: true, title: true },
        },
      },
    });
  }

  async update(serviceId: string, dto: UpdateServiceDto) {
    const existing = await this.prisma.service.findUnique({
      where: { service_id: serviceId },
    });
    if (!existing) {
      throw new NotFoundException('Service not found');
    }

    if (dto.stylist_id) {
      const stylist = await this.prisma.stylist.findUnique({
        where: { stylist_id: dto.stylist_id },
      });
      if (!stylist) {
        throw new NotFoundException('Assigned stylist not found');
      }
    }

    return this.prisma.service.update({
      where: { service_id: serviceId },
      data: {
        ...(dto.stylist_id !== undefined && { stylist_id: dto.stylist_id }),
        ...(dto.category !== undefined && { category: dto.category }),
        ...(dto.name !== undefined && { name: dto.name.trim() }),
        ...(dto.description !== undefined && {
          description: dto.description ? dto.description.trim() : null,
        }),
        ...(dto.price !== undefined && { price: dto.price }),
        ...(dto.duration_minutes !== undefined && {
          duration_minutes: dto.duration_minutes,
        }),
        ...(dto.points_reward !== undefined && {
          points_reward: dto.points_reward,
        }),
        ...(dto.is_active !== undefined && { is_active: dto.is_active }),
      },
      include: {
        stylist: {
          select: { stylist_id: true, name: true, gender: true, title: true },
        },
      },
    });
  }

  async deactivate(serviceId: string) {
    const existing = await this.prisma.service.findUnique({
      where: { service_id: serviceId },
    });
    if (!existing) {
      throw new NotFoundException('Service not found');
    }

    return this.prisma.service.update({
      where: { service_id: serviceId },
      data: { is_active: false },
    });
  }
}
