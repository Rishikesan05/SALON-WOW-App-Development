import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import {
  AvailabilityQueryDto,
  CreateStylistDto,
  GenderAvailabilityQueryDto,
  StylistsQueryDto,
  UpdateStylistDto,
} from './dto/stylists.dto';
import { StylistsService } from './stylists.service';

@Controller('stylists')
export class StylistsController {
  constructor(private readonly stylistsService: StylistsService) {}

  @Get()
  findAll(@Query() query: StylistsQueryDto) {
    return this.stylistsService.findAll(query);
  }

  @Get('slots/check')
  checkGenderAvailability(@Query() query: GenderAvailabilityQueryDto) {
    return this.stylistsService.checkGenderAvailability(query);
  }

  @Get(':id')
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.stylistsService.findOne(id);
  }

  @Get(':id/availability')
  getAvailability(@Param('id', ParseUUIDPipe) id: string, @Query() query: AvailabilityQueryDto) {
    return this.stylistsService.getStylistAvailability(id, query);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Post()
  create(@Body() dto: CreateStylistDto) {
    return this.stylistsService.create(dto);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Patch(':id')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateStylistDto) {
    return this.stylistsService.update(id, dto);
  }
}
