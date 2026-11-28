import type { IslamicPhaseId, Location } from '@islamic-day-dial/core';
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

export type CurrentMarkerState = {
  isNight: boolean;
  /** Only meaningful when isNight. Shape is astronomical; tilt needs a location. */
  moon: MoonAppearance | null;
};

export function getCurrentMarkerVisualState(
  currentPhase: IslamicPhaseId,
  now: Date,
  location: Location | null,
): CurrentMarkerState {
  const isNight = isNightPeriod(currentPhase);
  return {
    isNight,
    moon: isNight ? getMoonAppearance(now, location) : null,
  };
}
