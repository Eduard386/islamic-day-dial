import { describe, it, expect } from 'vitest';
import { isNightPeriod, getCurrentMarkerVisualState } from '../current-marker.js';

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

  it('returns a geographic moon only at night', () => {
    const nightState = getCurrentMarkerVisualState('isha_to_last_third', now, istanbul);
    const dayState = getCurrentMarkerVisualState('dhuhr_to_asr', now, istanbul);
    expect(nightState.moon?.geographicOrientation).toBe(true);
    expect(nightState.moon?.moonIllumination).toBeGreaterThan(0.4);
    expect(dayState.moon).toBeNull();
  });

  it('keeps the phase when coordinates are missing, without claiming a local tilt', () => {
    const state = getCurrentMarkerVisualState('isha_to_last_third', now, null);
    expect(state.moon?.geographicOrientation).toBe(false);
    expect(state.moon?.moonIllumination).toBeGreaterThan(0.4);
  });
});
