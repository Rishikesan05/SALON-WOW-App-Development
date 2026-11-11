import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AppController } from './app.controller';
import { AiModule } from './modules/ai/ai.module';
import { AppointmentsModule } from './modules/appointments/appointments.module';
import { AuthModule } from './modules/auth/auth.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { OffersModule } from './modules/offers/offers.module';
import { SalonModule } from './modules/salon/salon.module';
import { ServicesModule } from './modules/services/services.module';
import { StylistsModule } from './modules/stylists/stylists.module';
import { UsersModule } from './modules/users/users.module';
import { PrismaModule } from './prisma/prisma.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    PrismaModule,
    AuthModule,
    UsersModule,
    SalonModule,
    StylistsModule,
    ServicesModule,
    OffersModule,
    AppointmentsModule,
    NotificationsModule,
    AiModule,
  ],
  controllers: [AppController],
})
export class AppModule {}
