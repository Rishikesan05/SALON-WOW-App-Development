import {
  IsDateString,
  IsEnum,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
} from 'class-validator';
import { AppointmentStatus, Gender, PaymentType } from '@prisma/client';
import { PaginationQueryDto } from '../../../common/dto/pagination-query.dto';

export class CreateAppointmentDto {
  @IsOptional()
  @IsUUID()
  service_id?: string;

  @IsOptional()
  @IsUUID()
  offer_id?: string;

  @IsEnum(Gender)
  customer_gender: Gender;

  @Matches(/^\d{4}-\d{2}-\d{2}$/, {
    message: 'booking_date must be in YYYY-MM-DD format',
  })
  booking_date: string;

  @IsDateString()
  start_time: string;

  @IsOptional()
  @IsEnum(PaymentType)
  payment_type?: PaymentType = PaymentType.CASH;
}

export class AppointmentsQueryDto extends PaginationQueryDto {
  @IsOptional()
  @IsEnum(AppointmentStatus)
  status?: AppointmentStatus;

  @IsOptional()
  @Matches(/^\d{4}-\d{2}-\d{2}$/, {
    message: 'booking_date must be in YYYY-MM-DD format',
  })
  booking_date?: string;

  @IsOptional()
  @IsUUID()
  stylist_id?: string;

  @IsOptional()
  @IsEnum(Gender)
  customer_gender?: Gender;
}

export class RejectAppointmentDto {
  @IsOptional()
  @IsString()
  @MaxLength(255)
  reason?: string;
}
