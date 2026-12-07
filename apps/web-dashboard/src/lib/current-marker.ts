import type { IslamicPhaseId, Location, SunriseToDhuhrSubPeriod } from '@islamic-day-dial/core';
import { getMoonAppearance, type MoonAppearance } from '@islamic-day-dial/core';

/**
 * Night period: Maghrib→Fajr + Fajr sector (moon shown instead of black marker).
 */
const NIGHT_PHASES: Set<IslamicPhaseId> = new Set([
  'maghrib_to_isha',
  'isha_to_last_third',
  'midnight_to_last_third',
  'last_third_to_fajr',
  'fajr_to_sunrise',
]);

export function isNightPeriod(currentPhase: IslamicPhaseId): boolean {
  return NIGHT_PHASES.has(currentPhase);
}

/**
 * The moon shares the sun in the morning (Shuruq and Duha) and in the evening
 * (Asr). Midday and Dhuhr stay sun only. The caller still requires the moon
 * to be above the horizon.
 */
export function showsMoonBesideSun(
  currentPhase: IslamicPhaseId,
  sunriseSubPeriod: SunriseToDhuhrSubPeriod | null,
): boolean {
  if (currentPhase === 'asr_to_maghrib') return true;
  if (currentPhase === 'sunrise_to_dhuhr') return sunriseSubPeriod !== 'midday';
  return false;
}

/**
 * 1 while the moon trails the sun. 0 on the time marker, at both ends of the
 * day: it leaves the marker across the first `zoneDeg` after Shuruq, and
 * rejoins it across the last `zoneDeg` before Maghrib.
 */
export function moonTrailBesideSun(
  progressAngle: number,
  sunriseAngleDeg: number,
  maghribAngleDeg: number,
  zoneDeg = 10,
): number {
  const norm = (angle: number) => ((angle % 360) + 360) % 360;
  const progress = norm(progressAngle);
  const sinceSunrise = norm(progress - norm(sunriseAngleDeg));
  const untilMaghrib = norm(norm(maghribAngleDeg) - progress);
  const ease = (distance: number) => {
    const t = Math.min(1, Math.max(0, distance / zoneDeg));
    return t * t * (3 - 2 * t);
  };
  return Math.min(ease(sinceSunrise), ease(untilMaghrib));
}

export type CurrentMarkerState = {
  isNight: boolean;
  /** Shape is astronomical. Tilt and horizon need a location. */
  moon: MoonAppearance | null;
};

export function getCurrentMarkerVisualState(
  currentPhase: IslamicPhaseId,
  now: Date,
  location: Location | null,
): CurrentMarkerState {
  return {
    isNight: isNightPeriod(currentPhase),
    moon: getMoonAppearance(now, location),
  };
}
