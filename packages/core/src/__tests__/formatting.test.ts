import { describe, it, expect } from 'vitest';
import {
  formatHijriDate,
  formatHijriDateParts,
  formatCountdown,
  formatPhase,
  getSunriseToDhuhrSubPeriod,
  getSectorDisplayName,
  isAyyamAlBid,
} from '../formatting.js';
import { isFridayInTimeZone } from '../zoned-time.js';

describe('formatHijriDate', () => {
  it('formats day monthName year', () => {
    expect(formatHijriDate({ day: 14, monthNumber: 9, monthNameEn: 'Ramadan', year: 1447 }))
      .toBe('14 Ramadan 1447');
  });

  it('formats 1 Shawwal with year (Eid day)', () => {
    expect(formatHijriDate({ day: 1, monthNumber: 10, monthNameEn: 'Shawwal', year: 1447 }))
      .toBe('1 Shawwal 1447');
  });

  it('formats 10 Dhul Hijjah with year (Eid day)', () => {
    expect(formatHijriDate({ day: 10, monthNumber: 12, monthNameEn: 'Dhul Hijjah', year: 1447 }))
      .toBe('10 Dhul Hijjah 1447');
  });

  it('formats regular date on 2 Shawwal', () => {
    expect(formatHijriDate({ day: 2, monthNumber: 10, monthNameEn: 'Shawwal', year: 1447 }))
      .toBe('2 Shawwal 1447');
  });
});

describe('formatHijriDateParts', () => {
  it('keeps day and month on Eid al-Fitr with isEid true', () => {
    const parts = formatHijriDateParts({ day: 1, monthNumber: 10, monthNameEn: 'Shawwal', year: 1447 });
    expect(parts.dayMonth).toBe('1 Shawwal');
    expect(parts.year).toBe('1447');
    expect(parts.isEid).toBe(true);
  });

  it('keeps day and month on Eid al-Adha with isEid true', () => {
    const parts = formatHijriDateParts({ day: 10, monthNumber: 12, monthNameEn: 'Dhul Hijjah', year: 1447 });
    expect(parts.dayMonth).toBe('10 Dhul Hijjah');
    expect(parts.isEid).toBe(true);
  });
});

describe('formatCountdown', () => {
  it('formats as -HH:MM (no seconds)', () => {
    const ms = (1 * 3600 + 23 * 60 + 45) * 1000;
    expect(formatCountdown(ms)).toBe('-01:23');
  });

  it('returns -00:00 for 0', () => {
    expect(formatCountdown(0)).toBe('-00:00');
  });

  it('returns -00:00 for negative', () => {
    expect(formatCountdown(-5000)).toBe('-00:00');
  });

  it('pads single digits', () => {
    const ms = (0 * 3600 + 5 * 60 + 3) * 1000;
    expect(formatCountdown(ms)).toBe('-00:05');
  });
});

describe('formatPhase', () => {
  it('returns human-readable label', () => {
    expect(formatPhase('fajr_to_sunrise')).toBe('Fajr → Shuruq');
  });
});

describe('getSunriseToDhuhrSubPeriod', () => {
  const duhaStart = new Date('2025-03-16T03:36:00.000Z');
  const dhuhr = new Date('2025-03-16T09:15:00.000Z');

  it('returns sunrise before duha_start', () => {
    expect(getSunriseToDhuhrSubPeriod(new Date('2025-03-16T03:20:00.000Z'), duhaStart, dhuhr)).toBe('sunrise');
  });

  it('returns duha in the middle', () => {
    expect(getSunriseToDhuhrSubPeriod(new Date('2025-03-16T06:00:00.000Z'), duhaStart, dhuhr)).toBe('duha');
  });

  it('returns midday in last 5 min', () => {
    expect(getSunriseToDhuhrSubPeriod(new Date('2025-03-16T09:12:00.000Z'), duhaStart, dhuhr)).toBe('midday');
  });

  it('returns duha at exact duhaStart boundary', () => {
    expect(getSunriseToDhuhrSubPeriod(duhaStart, duhaStart, dhuhr)).toBe('duha');
  });

  it('returns sunrise one minute before duhaStart', () => {
    expect(getSunriseToDhuhrSubPeriod(new Date('2025-03-16T03:35:00.000Z'), duhaStart, dhuhr)).toBe('sunrise');
  });
});

describe('getSectorDisplayName', () => {
  const timeline = { duhaStart: new Date('2025-03-21T04:38:00.000Z'), dhuhr: new Date('2025-03-21T09:15:00.000Z') };

  it('returns Jumu\'ah on Friday in dhuhr_to_asr', () => {
    const friday = new Date('2025-03-21T10:00:00.000Z');
    expect(getSectorDisplayName(friday, 'dhuhr_to_asr', timeline)).toBe("Jumu'ah");
  });

  it('returns Dhuhr on Thursday in dhuhr_to_asr', () => {
    const thursday = new Date('2025-03-20T10:00:00.000Z');
    expect(getSectorDisplayName(thursday, 'dhuhr_to_asr', timeline)).toBe('Dhuhr');
  });

  it('returns Sunrise in sunrise sub-period', () => {
    const friday = new Date('2025-03-21T04:20:00.000Z');
    expect(getSectorDisplayName(friday, 'sunrise_to_dhuhr', timeline)).toBe('Shuruq');
  });

  it('returns Jumu\'ah on Friday in duha', () => {
    const friday = new Date('2025-03-21T06:00:00.000Z');
    expect(getSectorDisplayName(friday, 'sunrise_to_dhuhr', timeline)).toBe("Jumu'ah");
  });

  it('returns Istiwa on Friday in the last 5 minutes before Dhuhr', () => {
    const friday = new Date('2025-03-21T09:12:00.000Z');
    expect(getSectorDisplayName(friday, 'sunrise_to_dhuhr', timeline)).toBe('Istiwa');
  });

  it('returns Duha on Thursday in duha', () => {
    const thursdayTimeline = { duhaStart: new Date('2025-03-20T04:37:00.000Z'), dhuhr: new Date('2025-03-20T09:15:00.000Z') };
    const thursday = new Date('2025-03-20T06:00:00.000Z');
    expect(getSectorDisplayName(thursday, 'sunrise_to_dhuhr', thursdayTimeline)).toBe('Duha');
  });

  it('returns Maghrib for maghrib_to_isha', () => {
    expect(getSectorDisplayName(new Date(), 'maghrib_to_isha', timeline)).toBe('Maghrib');
  });

  it('returns Last 3rd in last_third_to_fajr (distinct from Isha sector)', () => {
    expect(getSectorDisplayName(new Date(), 'last_third_to_fajr', timeline)).toBe('Last 3rd');
  });

  it('uses the city Friday when the browser is already on Saturday', () => {
    // 22:00 UTC Friday is still Friday evening in New York and already Saturday in Dubai.
    const now = new Date('2026-03-20T22:00:00.000Z');
    expect(isFridayInTimeZone(now, 'America/New_York')).toBe(true);
    expect(isFridayInTimeZone(now, 'Asia/Dubai')).toBe(false);
    expect(getSectorDisplayName(now, 'dhuhr_to_asr', timeline, 'America/New_York')).toBe("Jumu'ah");
    expect(getSectorDisplayName(now, 'dhuhr_to_asr', timeline, 'Asia/Dubai')).toBe('Dhuhr');
  });
});

describe('isAyyamAlBid', () => {
  const date = (day: number, monthNumber: number) => ({
    day,
    monthNumber,
    monthNameEn: 'Jumada al-Thani',
    year: 1448,
  });

  it('is the 13th, 14th and 15th of a month', () => {
    expect(isAyyamAlBid(date(12, 6))).toBe(false);
    expect(isAyyamAlBid(date(13, 6))).toBe(true);
    expect(isAyyamAlBid(date(14, 6))).toBe(true);
    expect(isAyyamAlBid(date(15, 6))).toBe(true);
    expect(isAyyamAlBid(date(16, 6))).toBe(false);
  });

  it('leaves out the 13th of Dhul Hijjah and keeps the 14th and 15th', () => {
    expect(isAyyamAlBid(date(13, 12))).toBe(false);
    expect(isAyyamAlBid(date(14, 12))).toBe(true);
    expect(isAyyamAlBid(date(15, 12))).toBe(true);
  });
});
