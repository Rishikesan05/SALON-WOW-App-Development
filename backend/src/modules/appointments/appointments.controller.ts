import { Body, Controller, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { Role } from '@prisma/client';
import { AuthenticatedUser, CurrentUser } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { AppointmentsService } from './appointments.service';
import {
  AppointmentsQueryDto,
  CreateAppointmentDto,
  RejectAppointmentDto,
} from './dto/appointments.dto';

@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('appointments')
export class AppointmentsController {
  constructor(private readonly appointmentsService: AppointmentsService) {}

  @Post()
  create(@CurrentUser('user_id') userId: string, @Body() dto: CreateAppointmentDto) {
    return this.appointmentsService.create(userId, dto);
  }

  @Get('my')
  findMyAppointments(@CurrentUser('user_id') userId: string, @Query() query: AppointmentsQueryDto) {
    return this.appointmentsService.findMyAppointments(userId, query);
  }

  @Roles(Role.ADMIN)
  @Get('dashboard')
  getDashboardSummary() {
    return this.appointmentsService.getDashboardSummary();
  }

  @Roles(Role.ADMIN)
  @Get()
  findAll(@Query() query: AppointmentsQueryDto) {
    return this.appointmentsService.findAll(query);
  }

  @Get(':id')
  findOne(@Param('id') id: string, @CurrentUser() user: AuthenticatedUser) {
    return this.appointmentsService.findOne(id, user);
  }

  @Roles(Role.ADMIN)
  @Patch(':id/confirm')
  confirm(@Param('id') id: string) {
    return this.appointmentsService.confirm(id);
  }

  @Roles(Role.ADMIN)
  @Patch(':id/reject')
  reject(@Param('id') id: string, @Body() dto: RejectAppointmentDto) {
    return this.appointmentsService.reject(id, dto);
  }

  @Roles(Role.ADMIN)
  @Patch(':id/complete')
  complete(@Param('id') id: string) {
    return this.appointmentsService.complete(id);
  }
}
