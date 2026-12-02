-- ==============================================================================
-- Custom SQL Reference: Overlapping Appointment Exclusion Constraint
-- ==============================================================================
-- Enables btree_gist and guarantees no two PENDING or CONFIRMED appointments
-- can overlap for the same stylist_id. Since Salon WOW operates 1 Male stylist
-- and 1 Female stylist, opposite-gender bookings at the same timestamp succeed
-- while same-gender double-bookings are blocked at the PostgreSQL level.
-- ==============================================================================

CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE "appointments"
DROP CONSTRAINT IF EXISTS "no_overlapping_stylist_appointments";

ALTER TABLE "appointments"
ADD CONSTRAINT "no_overlapping_stylist_appointments"
EXCLUDE USING gist (
  stylist_id WITH =,
  tstzrange(start_time, end_time) WITH &&
)
WHERE (status IN ('PENDING', 'CONFIRMED'));
