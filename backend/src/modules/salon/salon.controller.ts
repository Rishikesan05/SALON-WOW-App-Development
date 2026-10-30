import {
  Body,
  Controller,
  Delete,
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
  CreateScheduleBlockDto,
  ScheduleBlocksQueryDto,
  UpdateSalonSettingsDto,
} from './dto/salon.dto';
import { SalonService } from './salon.service';

@Controller('salon')
export class SalonController {
  constructor(private readonly salonService: SalonService) {}

  @Get('settings')
  getSettings() {
    return this.salonService.getSettings();
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Patch('settings')
  updateSettings(@Body() dto: UpdateSalonSettingsDto) {
    return this.salonService.updateSettings(dto);
  }

  @Get('schedule-blocks')
  getScheduleBlocks(@Query() query: ScheduleBlocksQueryDto) {
    return this.salonService.getScheduleBlocks(query);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Post('schedule-blocks')
  createScheduleBlock(@Body() dto: CreateScheduleBlockDto) {
    return this.salonService.createScheduleBlock(dto);
  }

  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.ADMIN)
  @Delete('schedule-blocks/:id')
  removeScheduleBlock(@Param('id', ParseUUIDPipe) id: string) {
    return this.salonService.removeScheduleBlock(id);
  }
}
