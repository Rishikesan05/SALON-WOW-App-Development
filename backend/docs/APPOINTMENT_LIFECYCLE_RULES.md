# Salon WOW — Appointment Lifecycle & Backend Business Rules

This document specifies the core backend service rules governing the **9-Table Production Database Schema** (`prisma/schema.prisma`) for Salon WOW.

---

## 1. Appointment Status Flow (No Self-Service Cancel)
- Supported statuses: `PENDING`, `CONFIRMED`, `COMPLETED`, `REJECTED`.
- There is **no self-service cancel status**. Customers contact the salon directly if changes are needed; Admin manages transitions (`PENDING` → `CONFIRMED` | `REJECTED`, and `CONFIRMED` → `COMPLETED`).
- Each booking uses a single human-readable primary key (`appointment_id`, e.g. `WOW-84920`).

## 2. 1-Male + 1-Female Stylist Floor Concurrency
- Salon WOW operates **2 active floor stylists**: 1 `MALE` stylist and 1 `FEMALE` stylist.
- Every booking confirms `customer_gender` (`MALE` | `FEMALE`) and routes to the matching stylist (`stylist_id`), and each `service` / `offer` is directly assigned to its performing `stylist_id`.
- **Same-gender concurrency is blocked**: enforced by PostgreSQL GiST exclusion constraint `no_overlapping_stylist_appointments` on `(stylist_id, tstzrange(start_time, end_time)) WHERE (status IN ('PENDING', 'CONFIRMED'))`.
- **Opposite-gender concurrency is allowed**: a `MALE` booking and a `FEMALE` booking at the same time slot succeed concurrently because they target different stylists.

## 3. Standard Working Hours & Admin Schedule Blocks
- Default salon operating hours (`opens_at`, `closes_at`, default `09:00:00` – `19:00:00`) are stored directly in `salon_settings`.
- Specific closures, holidays, maintenance windows, or stylist leaves are stored in `schedule_blocks` (`stylist_id IS NULL` blocks the entire salon; a non-null `stylist_id` blocks only that stylist).
- Customer bookings overlapping any matching `schedule_blocks` window must be rejected at validation time.

## 4. Server-Side Pricing, Cash Payments & Offer Redemption
- **Zero-Trust Client Pricing**: The server derives `total_amount` and `points_to_award` directly from `services` or `offers` — never trusting client-supplied amounts.
- **Cash at Salon (`CASH`)**: Payment is collected in person when the service is rendered; `COMPLETED` marks the visit settled.
- **Offers (`CASH` or `WOW_POINTS`)**: Offers can be booked by paying full `cash_price` OR redeeming full `points_cost` (`payment_type = 'WOW_POINTS'`, `total_amount = 0.00`).

## 5. WOW Points & Loyalty Tier Rules
- Each service defines a fixed `points_reward` (default `50`).
- When a booking is created, `points_to_award` snapshots the reward amount (or `0` for `WOW_POINTS` redemptions).
- **Atomic Award on Completion**: Points are added to `users.loyalty_points` **only** when the appointment transitions to `COMPLETED`, inside a single database transaction.
- `users.loyalty_tier` (`SILVER`, `GOLD`, `PLATINUM`) reflects the customer's tier for tier-targeted offers (`offers.target_tier`).

## 6. AI Hairstyle Consultation (On-the-Fly, No Media Persistence)
- Users hold at most `2` credits (`users.ai_credits`, enforced by `CHECK (ai_credits >= 0 AND ai_credits <= 2)`).
- Uploaded selfie photos and generated recommendations are **never stored in the database**. Analysis runs on-the-fly and users save results directly to their device gallery.

## 7. Event-Driven Notifications
- Records in `notifications` (`BOOKING`, `POINTS`, `OFFER`) are created for booking confirmations/rejections, points awarded upon completion, and promotional offers.
