-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "Role" AS ENUM ('CUSTOMER', 'ADMIN');

-- CreateEnum
CREATE TYPE "Gender" AS ENUM ('MALE', 'FEMALE');

-- CreateEnum
CREATE TYPE "LoyaltyTier" AS ENUM ('SILVER', 'GOLD', 'PLATINUM');

-- CreateEnum
CREATE TYPE "StylistStatus" AS ENUM ('ACTIVE', 'INACTIVE');

-- CreateEnum
CREATE TYPE "SlotStatus" AS ENUM ('AVAILABLE', 'BOOKED');

-- CreateEnum
CREATE TYPE "ServiceCategory" AS ENUM ('MEN', 'WOMEN', 'KIDS', 'UNISEX');

-- CreateEnum
CREATE TYPE "OfferTargetTier" AS ENUM ('ALL', 'SILVER', 'GOLD', 'PLATINUM');

-- CreateEnum
CREATE TYPE "OfferStatus" AS ENUM ('ACTIVE', 'EXPIRED');

-- CreateEnum
CREATE TYPE "AppointmentStatus" AS ENUM ('PENDING', 'CONFIRMED', 'COMPLETED', 'REJECTED');

-- CreateEnum
CREATE TYPE "PaymentType" AS ENUM ('CASH', 'WOW_POINTS');

-- CreateEnum
CREATE TYPE "NotificationType" AS ENUM ('BOOKING', 'POINTS', 'OFFER');

-- CreateTable
CREATE TABLE "users" (
    "user_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "full_name" VARCHAR(100) NOT NULL,
    "phone" VARCHAR(15) NOT NULL,
    "email" VARCHAR(150) NOT NULL,
    "password_hash" VARCHAR(255) NOT NULL,
    "profile_pic_url" TEXT,
    "role" "Role" NOT NULL DEFAULT 'CUSTOMER',
    "gender" "Gender" NOT NULL,
    "city_location" VARCHAR(100) NOT NULL DEFAULT 'Belihuloya',
    "ai_credits" INTEGER NOT NULL DEFAULT 2,
    "loyalty_points" INTEGER NOT NULL DEFAULT 100,
    "loyalty_tier" "LoyaltyTier" NOT NULL DEFAULT 'SILVER',

    CONSTRAINT "users_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "salon_settings" (
    "salon_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" VARCHAR(100) NOT NULL DEFAULT 'Salon WOW',
    "phone" VARCHAR(15) NOT NULL DEFAULT '+94771234567',
    "address" TEXT NOT NULL,
    "city" VARCHAR(50) NOT NULL DEFAULT 'Belihuloya',
    "latitude" DECIMAL(10,7),
    "longitude" DECIMAL(10,7),
    "established_year" INTEGER NOT NULL DEFAULT 2019,
    "currency" CHAR(3) NOT NULL DEFAULT 'LKR',
    "opens_at" TIME(0) NOT NULL DEFAULT '09:00:00'::time,
    "closes_at" TIME(0) NOT NULL DEFAULT '19:00:00'::time,
    "google_rating" DECIMAL(2,1) NOT NULL DEFAULT 4.9,
    "google_review_count" INTEGER NOT NULL DEFAULT 184,

    CONSTRAINT "salon_settings_pkey" PRIMARY KEY ("salon_id")
);

-- CreateTable
CREATE TABLE "schedule_blocks" (
    "block_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "salon_id" UUID NOT NULL,
    "stylist_id" UUID,
    "title" VARCHAR(100) NOT NULL,
    "reason" TEXT,
    "start_time" TIMESTAMPTZ(6) NOT NULL,
    "end_time" TIMESTAMPTZ(6) NOT NULL,
    "is_full_day" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "schedule_blocks_pkey" PRIMARY KEY ("block_id")
);

-- CreateTable
CREATE TABLE "stylists" (
    "stylist_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" VARCHAR(100) NOT NULL,
    "gender" "Gender" NOT NULL,
    "title" VARCHAR(100) NOT NULL,
    "specialization" TEXT NOT NULL,
    "experience_years" INTEGER NOT NULL,
    "status" "StylistStatus" NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT "stylists_pkey" PRIMARY KEY ("stylist_id")
);

-- CreateTable
CREATE TABLE "time_slots" (
    "slot_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "stylist_id" UUID NOT NULL,
    "date" DATE NOT NULL,
    "start_time" TIMESTAMPTZ(6) NOT NULL,
    "end_time" TIMESTAMPTZ(6) NOT NULL,
    "status" "SlotStatus" NOT NULL DEFAULT 'AVAILABLE',

    CONSTRAINT "time_slots_pkey" PRIMARY KEY ("slot_id")
);

-- CreateTable
CREATE TABLE "services" (
    "service_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "stylist_id" UUID NOT NULL,
    "category" "ServiceCategory" NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "description" VARCHAR(255),
    "price" DECIMAL(10,2) NOT NULL,
    "duration_minutes" INTEGER NOT NULL,
    "points_reward" INTEGER NOT NULL DEFAULT 50,
    "is_active" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "services_pkey" PRIMARY KEY ("service_id")
);

-- CreateTable
CREATE TABLE "offers" (
    "offer_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "stylist_id" UUID NOT NULL,
    "title" VARCHAR(100) NOT NULL,
    "description" TEXT,
    "cash_price" DECIMAL(10,2) NOT NULL,
    "points_cost" INTEGER NOT NULL,
    "valid_until" DATE NOT NULL,
    "target_tier" "OfferTargetTier" NOT NULL DEFAULT 'ALL',
    "status" "OfferStatus" NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT "offers_pkey" PRIMARY KEY ("offer_id")
);

-- CreateTable
CREATE TABLE "appointments" (
    "appointment_id" VARCHAR(20) NOT NULL,
    "customer_id" UUID NOT NULL,
    "customer_gender" "Gender" NOT NULL,
    "stylist_id" UUID NOT NULL,
    "service_id" UUID,
    "offer_id" UUID,
    "booking_date" DATE NOT NULL,
    "start_time" TIMESTAMPTZ(6) NOT NULL,
    "end_time" TIMESTAMPTZ(6) NOT NULL,
    "status" "AppointmentStatus" NOT NULL DEFAULT 'PENDING',
    "total_amount" DECIMAL(10,2) NOT NULL,
    "payment_type" "PaymentType" NOT NULL DEFAULT 'CASH',
    "points_to_award" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "appointments_pkey" PRIMARY KEY ("appointment_id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "notification_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_id" UUID NOT NULL,
    "title" VARCHAR(100) NOT NULL,
    "message" TEXT NOT NULL,
    "type" "NotificationType" NOT NULL,
    "is_read" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("notification_id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_phone_key" ON "users"("phone");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE INDEX "schedule_blocks_salon_id_start_time_end_time_idx" ON "schedule_blocks"("salon_id", "start_time", "end_time");

-- CreateIndex
CREATE INDEX "schedule_blocks_stylist_id_start_time_end_time_idx" ON "schedule_blocks"("stylist_id", "start_time", "end_time");

-- CreateIndex
CREATE INDEX "time_slots_stylist_id_date_idx" ON "time_slots"("stylist_id", "date");

-- CreateIndex
CREATE INDEX "services_category_is_active_idx" ON "services"("category", "is_active");

-- CreateIndex
CREATE INDEX "services_stylist_id_idx" ON "services"("stylist_id");

-- CreateIndex
CREATE INDEX "offers_status_valid_until_idx" ON "offers"("status", "valid_until");

-- CreateIndex
CREATE INDEX "offers_stylist_id_idx" ON "offers"("stylist_id");

-- CreateIndex
CREATE INDEX "appointments_stylist_id_start_time_idx" ON "appointments"("stylist_id", "start_time");

-- CreateIndex
CREATE INDEX "appointments_customer_id_booking_date_idx" ON "appointments"("customer_id", "booking_date");

-- CreateIndex
CREATE INDEX "appointments_status_idx" ON "appointments"("status");

-- CreateIndex
CREATE INDEX "appointments_created_at_idx" ON "appointments"("created_at" DESC);

-- CreateIndex
CREATE INDEX "notifications_user_id_is_read_created_at_idx" ON "notifications"("user_id", "is_read", "created_at" DESC);

-- AddForeignKey
ALTER TABLE "schedule_blocks" ADD CONSTRAINT "schedule_blocks_salon_id_fkey" FOREIGN KEY ("salon_id") REFERENCES "salon_settings"("salon_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "schedule_blocks" ADD CONSTRAINT "schedule_blocks_stylist_id_fkey" FOREIGN KEY ("stylist_id") REFERENCES "stylists"("stylist_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "time_slots" ADD CONSTRAINT "time_slots_stylist_id_fkey" FOREIGN KEY ("stylist_id") REFERENCES "stylists"("stylist_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "services" ADD CONSTRAINT "services_stylist_id_fkey" FOREIGN KEY ("stylist_id") REFERENCES "stylists"("stylist_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "offers" ADD CONSTRAINT "offers_stylist_id_fkey" FOREIGN KEY ("stylist_id") REFERENCES "stylists"("stylist_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "users"("user_id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_stylist_id_fkey" FOREIGN KEY ("stylist_id") REFERENCES "stylists"("stylist_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_service_id_fkey" FOREIGN KEY ("service_id") REFERENCES "services"("service_id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_offer_id_fkey" FOREIGN KEY ("offer_id") REFERENCES "offers"("offer_id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("user_id") ON DELETE CASCADE ON UPDATE CASCADE;
