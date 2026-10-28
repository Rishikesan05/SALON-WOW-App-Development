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
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import {
  AdjustLoyaltyDto,
  ChangePasswordDto,
  UpdateProfileDto,
  UsersQueryDto,
} from './dto/users.dto';
import { UsersService } from './users.service';

@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('profile')
  getProfile(@CurrentUser('user_id') userId: string) {
    return this.usersService.getProfile(userId);
  }

  @Patch('profile')
  updateProfile(@CurrentUser('user_id') userId: string, @Body() dto: UpdateProfileDto) {
    return this.usersService.updateProfile(userId, dto);
  }

  @Patch('change-password')
  changePassword(@CurrentUser('user_id') userId: string, @Body() dto: ChangePasswordDto) {
    return this.usersService.changePassword(userId, dto);
  }

  @Post('ai-credits/consume')
  consumeAiCredit(@CurrentUser('user_id') userId: string) {
    return this.usersService.consumeAiCredit(userId);
  }

  @Roles(Role.ADMIN)
  @Get()
  findAllCustomers(@Query() query: UsersQueryDto) {
    return this.usersService.findAllCustomers(query);
  }

  @Roles(Role.ADMIN)
  @Get(':id')
  findCustomerById(@Param('id', ParseUUIDPipe) id: string) {
    return this.usersService.findCustomerById(id);
  }

  @Roles(Role.ADMIN)
  @Patch(':id/loyalty')
  adjustLoyaltyPoints(@Param('id', ParseUUIDPipe) id: string, @Body() dto: AdjustLoyaltyDto) {
    return this.usersService.adjustLoyaltyPoints(id, dto);
  }
}
