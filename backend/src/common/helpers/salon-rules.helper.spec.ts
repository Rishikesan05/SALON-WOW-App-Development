import { LoyaltyTier, OfferTargetTier } from '@prisma/client';
import {
  calculateLoyaltyTier,
  colomboWallTimeToUtc,
  isOfferTierEligible,
  stripPasswordHash,
  timeColumnToMinutesOfDay,
  toColomboDateString,
  toColomboMinutesOfDay,
} from './salon-rules.helper';

describe('salon-rules.helper', () => {
  it('derives loyalty tier thresholds accurately', () => {
    expect(calculateLoyaltyTier(0)).toBe(LoyaltyTier.SILVER);
    expect(calculateLoyaltyTier(499)).toBe(LoyaltyTier.SILVER);
    expect(calculateLoyaltyTier(500)).toBe(LoyaltyTier.GOLD);
    expect(calculateLoyaltyTier(1499)).toBe(LoyaltyTier.GOLD);
    expect(calculateLoyaltyTier(1500)).toBe(LoyaltyTier.PLATINUM);
  });

  it('validates offer tier eligibility hierarchically', () => {
    expect(isOfferTierEligible(LoyaltyTier.SILVER, OfferTargetTier.ALL)).toBe(true);
    expect(isOfferTierEligible(LoyaltyTier.SILVER, OfferTargetTier.GOLD)).toBe(false);
    expect(isOfferTierEligible(LoyaltyTier.GOLD, OfferTargetTier.GOLD)).toBe(true);
    expect(isOfferTierEligible(LoyaltyTier.PLATINUM, OfferTargetTier.GOLD)).toBe(true);
  });

  it('handles Asia/Colombo (+05:30) wall-clock conversions accurately', () => {
    const utcFor10AmColombo = colomboWallTimeToUtc('2026-12-05', 10 * 60);
    expect(toColomboDateString(utcFor10AmColombo)).toBe('2026-12-05');
    expect(toColomboMinutesOfDay(utcFor10AmColombo)).toBe(600);

    const timeCol = new Date(Date.UTC(1970, 0, 1, 9, 0, 0));
    expect(timeColumnToMinutesOfDay(timeCol)).toBe(540);
  });

  it('strips password_hash without mutating original fields', () => {
    const safe = stripPasswordHash({
      user_id: 'u1',
      email: 'test@gmail.com',
      password_hash: 'secret_hash',
    });
    expect(safe).toEqual({ user_id: 'u1', email: 'test@gmail.com' });
    expect('password_hash' in safe).toBe(false);
  });
});
