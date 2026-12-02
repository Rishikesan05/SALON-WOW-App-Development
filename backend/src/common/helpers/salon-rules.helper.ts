import { LoyaltyTier, OfferTargetTier, User } from '@prisma/client';

/**
 * Sri Lanka Standard Time (Asia/Colombo) is a fixed UTC+05:30 offset with no DST.
 */
const COLOMBO_OFFSET_MINUTES = 330;

const TIER_RANK: Record<LoyaltyTier, number> = {
  SILVER: 1,
  GOLD: 2,
  PLATINUM: 3,
};

/**
 * Derives membership tier from current WOW Points balance.
 */
export function calculateLoyaltyTier(points: number): LoyaltyTier {
  if (points >= 1500) return LoyaltyTier.PLATINUM;
  if (points >= 500) return LoyaltyTier.GOLD;
  return LoyaltyTier.SILVER;
}

/**
 * Checks whether a customer's loyalty tier qualifies for an offer's target tier.
 */
export function isOfferTierEligible(userTier: LoyaltyTier, targetTier: OfferTargetTier): boolean {
  if (targetTier === OfferTargetTier.ALL) return true;
  return TIER_RANK[userTier] >= TIER_RANK[targetTier];
}

/**
 * Converts a Date timestamp to minutes since midnight in Asia/Colombo (+05:30).
 */
export function toColomboMinutesOfDay(date: Date): number {
  const colomboMs = date.getTime() + COLOMBO_OFFSET_MINUTES * 60 * 1000;
  const colomboDate = new Date(colomboMs);
  return colomboDate.getUTCHours() * 60 + colomboDate.getUTCMinutes();
}

/**
 * Extracts wall-clock minutes since midnight from a PostgreSQL TIME column value
 * (Prisma returns TIME values anchored on 1970-01-01 in UTC).
 */
export function timeColumnToMinutesOfDay(timeValue: Date): number {
  return timeValue.getUTCHours() * 60 + timeValue.getUTCMinutes();
}

/**
 * Formats YYYY-MM-DD in Asia/Colombo for a given Date.
 */
export function toColomboDateString(date: Date): string {
  const colomboMs = date.getTime() + COLOMBO_OFFSET_MINUTES * 60 * 1000;
  return new Date(colomboMs).toISOString().slice(0, 10);
}

/**
 * Parses a YYYY-MM-DD date string and HH:MM (Colombo local time) into a UTC Date.
 */
export function colomboWallTimeToUtc(dateStr: string, minutesOfDay: number): Date {
  const hours = Math.floor(minutesOfDay / 60);
  const mins = minutesOfDay % 60;
  const hh = String(hours).padStart(2, '0');
  const mm = String(mins).padStart(2, '0');
  return new Date(`${dateStr}T${hh}:${mm}:00+05:30`);
}

/**
 * Removes sensitive password hash before serializing user records.
 */
export function stripPasswordHash<T extends Partial<User>>(user: T): Omit<T, 'password_hash'> {
  // eslint-disable-next-line @typescript-eslint/no-unused-vars
  const { password_hash, ...safeUser } = user;
  return safeUser;
}
