import { describe, it, expect } from 'vitest';
import { isNightPeriod, getCurrentMarkerVisualState, moonTrailBesideSun, showsMoonBesideSun } from '../current-marker.js';

describe('isNightPeriod', () => {
  it('returns true for maghrib_to_isha', () => {
    expect(isNightPeriod('maghrib_to_isha')).toBe(true);
  });

  it('returns true for isha_to_last_third', () => {
    expect(isNightPeriod('isha_to_last_third')).toBe(true);
  });

  it('returns true for last_third_to_fajr', () => {
    expect(isNightPeriod('last_third_to_fajr')).toBe(true);
  });

  it('returns true for fajr_to_sunrise (moon shown instead of black marker)', () => {
    expect(isNightPeriod('fajr_to_sunrise')).toBe(true);
  });

  it('returns false for sunrise_to_dhuhr', () => {
    expect(isNightPeriod('sunrise_to_dhuhr')).toBe(false);
  });

  it('returns false for dhuhr_to_asr', () => {
    expect(isNightPeriod('dhuhr_to_asr')).toBe(false);
  });

  it('returns false for asr_to_maghrib', () => {
    expect(isNightPeriod('asr_to_maghrib')).toBe(false);
  });
});

describe('showsMoonBesideSun', () => {
  it('shares the morning and the evening, and leaves the middle of the day to the sun', () => {
    expect(showsMoonBesideSun('sunrise_to_dhuhr', 'sunrise')).toBe(true);
    expect(showsMoonBesideSun('sunrise_to_dhuhr', 'duha')).toBe(true);
    expect(showsMoonBesideSun('sunrise_to_dhuhr', 'midday')).toBe(false);
    expect(showsMoonBesideSun('dhuhr_to_asr', null)).toBe(false);
    expect(showsMoonBesideSun('asr_to_maghrib', null)).toBe(true);
    expect(showsMoonBesideSun('isha_to_last_third', null)).toBe(false);
    expect(showsMoonBesideSun('fajr_to_sunrise', null)).toBe(false);
  });
});

describe('moonTrailBesideSun', () => {
  it('leaves the marker after Shuruq and rejoins it before Maghrib', () => {
    expect(moonTrailBesideSun(0, 200, 20)).toBe(1);
    expect(moonTrailBesideSun(15, 200, 20)).toBeCloseTo(0.5, 5);
    expect(moonTrailBesideSun(20, 200, 20)).toBe(0);
    expect(moonTrailBesideSun(355, 200, 5)).toBe(1);
    expect(moonTrailBesideSun(0, 200, 5)).toBeCloseTo(0.5, 5);

    expect(moonTrailBesideSun(0, 0, 180)).toBe(0);
    expect(moonTrailBesideSun(5, 0, 180)).toBeCloseTo(0.5, 5);
    expect(moonTrailBesideSun(20, 0, 180)).toBe(1);
    expect(moonTrailBesideSun(355, 350, 100)).toBeCloseTo(0.5, 5);
  });
});

describe('getCurrentMarkerVisualState', () => {
  const now = new Date('2025-01-06T15:40:00Z');
  const istanbul = { latitude: 41.0082, longitude: 28.9784 };

  it('returns isNight true for night phases', () => {
    const state = getCurrentMarkerVisualState('isha_to_last_third', now, istanbul);
    expect(state.isNight).toBe(true);
  });

  it('returns isNight false for day phases', () => {
    const state = getCurrentMarkerVisualState('dhuhr_to_asr', now, istanbul);
    expect(state.isNight).toBe(false);
  });

  it('returns a geographic moon by day and by night', () => {
    const nightState = getCurrentMarkerVisualState('isha_to_last_third', now, istanbul);
    const dayState = getCurrentMarkerVisualState('dhuhr_to_asr', now, istanbul);
    expect(nightState.moon?.geographicOrientation).toBe(true);
    expect(nightState.moon?.moonIllumination).toBeGreaterThan(0.4);
    expect(dayState.moon?.geographicOrientation).toBe(true);
    expect(dayState.moon?.aboveHorizon).toBe(true);
  });

  it('keeps the phase when coordinates are missing, without claiming a local tilt', () => {
    const state = getCurrentMarkerVisualState('isha_to_last_third', now, null);
    expect(state.moon?.geographicOrientation).toBe(false);
    expect(state.moon?.moonIllumination).toBeGreaterThan(0.4);
    expect(state.moon?.aboveHorizon).toBe(true);
  });

  it('carries horizon visibility on the night moon', () => {
    const down = new Date('2025-01-02T20:00:00Z');
    const located = getCurrentMarkerVisualState('isha_to_last_third', down, istanbul);
    const missing = getCurrentMarkerVisualState('isha_to_last_third', down, null);
    expect(located.moon?.aboveHorizon).toBe(false);
    expect(missing.moon?.aboveHorizon).toBe(true);
  });
});
