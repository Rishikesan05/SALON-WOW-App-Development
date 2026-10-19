-- ==============================================================================
-- Data Integrity Constraints & Concurrency Protection (9-Table Production DB)
-- Project: SALON-WOW
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. Users Constraints (+94 phone, @gmail.com email, AI credits cap 2, points)
-- ------------------------------------------------------------------------------
ALTER TABLE "users" DROP CONSTRAINT IF EXISTS "users_phone_e164_lk";
ALTER TABLE "users" ADD CONSTRAINT "users_phone_e164_lk"
  CHECK (phone ~ '^\+94[0-9]{9}$');

ALTER TABLE "users" DROP CONSTRAINT IF EXISTS "users_gmail_only";
ALTER TABLE "users" ADD CONSTRAINT "users_gmail_only"
  CHECK (email ~* '^[^@\s]+@gmail\.com$');

ALTER TABLE "users" DROP CONSTRAINT IF EXISTS "users_ai_credits_range";
ALTER TABLE "users" ADD CONSTRAINT "users_ai_credits_range"
  CHECK (ai_credits >= 0 AND ai_credits <= 2);

ALTER TABLE "users" DROP CONSTRAINT IF EXISTS "users_loyalty_points_non_negative";
ALTER TABLE "users" ADD CONSTRAINT "users_loyalty_points_non_negative"
  CHECK (loyalty_points >= 0);

-- ------------------------------------------------------------------------------
-- 2. Salon Settings & Schedule Blocks Constraints
-- ------------------------------------------------------------------------------
ALTER TABLE "salon_settings" DROP CONSTRAINT IF EXISTS "salon_settings_hours_valid";
ALTER TABLE "salon_settings" ADD CONSTRAINT "salon_settings_hours_valid"
  CHECK (closes_at > opens_at);

ALTER TABLE "salon_settings" DROP CONSTRAINT IF EXISTS "salon_settings_google_rating_range";
ALTER TABLE "salon_settings" ADD CONSTRAINT "salon_settings_google_rating_range"
  CHECK (google_rating >= 0 AND google_rating <= 5);

ALTER TABLE "salon_settings" DROP CONSTRAINT IF EXISTS "salon_settings_google_reviews_non_negative";
ALTER TABLE "salon_settings" ADD CONSTRAINT "salon_settings_google_reviews_non_negative"
  CHECK (google_review_count >= 0);

ALTER TABLE "schedule_blocks" DROP CONSTRAINT IF EXISTS "schedule_blocks_time_valid";
ALTER TABLE "schedule_blocks" ADD CONSTRAINT "schedule_blocks_time_valid"
  CHECK (end_time > start_time);

-- ------------------------------------------------------------------------------
-- 3. Stylists, Time Slots, Services & Offers Constraints
-- ------------------------------------------------------------------------------
ALTER TABLE "stylists" DROP CONSTRAINT IF EXISTS "stylists_experience_non_negative";
ALTER TABLE "stylists" ADD CONSTRAINT "stylists_experience_non_negative"
  CHECK (experience_years >= 0);

ALTER TABLE "time_slots" DROP CONSTRAINT IF EXISTS "time_slots_time_valid";
ALTER TABLE "time_slots" ADD CONSTRAINT "time_slots_time_valid"
  CHECK (end_time > start_time);

ALTER TABLE "services" DROP CONSTRAINT IF EXISTS "services_price_non_negative";
ALTER TABLE "services" ADD CONSTRAINT "services_price_non_negative"
  CHECK (price >= 0);

ALTER TABLE "services" DROP CONSTRAINT IF EXISTS "services_duration_positive";
ALTER TABLE "services" ADD CONSTRAINT "services_duration_positive"
  CHECK (duration_minutes > 0);

ALTER TABLE "services" DROP CONSTRAINT IF EXISTS "services_points_reward_non_negative";
ALTER TABLE "services" ADD CONSTRAINT "services_points_reward_non_negative"
  CHECK (points_reward >= 0);

ALTER TABLE "offers" DROP CONSTRAINT IF EXISTS "offers_cash_price_non_negative";
ALTER TABLE "offers" ADD CONSTRAINT "offers_cash_price_non_negative"
  CHECK (cash_price >= 0);

ALTER TABLE "offers" DROP CONSTRAINT IF EXISTS "offers_points_cost_non_negative";
ALTER TABLE "offers" ADD CONSTRAINT "offers_points_cost_non_negative"
  CHECK (points_cost >= 0);

-- ------------------------------------------------------------------------------
-- 4. Appointments Constraints & 1-Male / 1-Female Overlap Protection
-- ------------------------------------------------------------------------------
ALTER TABLE "appointments" DROP CONSTRAINT IF EXISTS "appointments_time_valid";
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_time_valid"
  CHECK (end_time > start_time);

ALTER TABLE "appointments" DROP CONSTRAINT IF EXISTS "appointments_total_amount_non_negative";
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_total_amount_non_negative"
  CHECK (total_amount >= 0);

ALTER TABLE "appointments" DROP CONSTRAINT IF EXISTS "appointments_points_to_award_non_negative";
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_points_to_award_non_negative"
  CHECK (points_to_award >= 0);

ALTER TABLE "appointments" DROP CONSTRAINT IF EXISTS "appointments_service_or_offer_required";
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_service_or_offer_required"
  CHECK (service_id IS NOT NULL OR offer_id IS NOT NULL);

-- Enable btree_gist so PostgreSQL can enforce non-overlapping bookings per stylist
CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE "appointments" DROP CONSTRAINT IF EXISTS "no_overlapping_stylist_appointments";
ALTER TABLE "appointments"
ADD CONSTRAINT "no_overlapping_stylist_appointments"
EXCLUDE USING gist (
  stylist_id WITH =,
  tstzrange(start_time, end_time) WITH &&
)
WHERE (status IN ('PENDING', 'CONFIRMED'));
