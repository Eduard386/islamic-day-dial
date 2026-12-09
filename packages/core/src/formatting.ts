import type { HijriDate, IslamicPhaseId } from './types.js';
import { isFridayInTimeZone } from './zoned-time.js';

export function formatHijriDate(date: HijriDate): string {
  return `${date.day} ${date.monthNameEn} ${date.year}`;
}

export type HijriDateParts = {
  dayMonth: string;
  year: string;
  isEid: boolean;
};

export function formatHijriDateParts(date: HijriDate): HijriDateParts {
  const dayMonth = `${date.day} ${date.monthNameEn}`;
  const isEid =
    (date.monthNumber === 10 && date.day === 1) ||
    (date.monthNumber === 12 && date.day === 10);
  return { dayMonth, year: String(date.year), isEid };
}

/** The white days are the 13th, 14th and 15th. The 13th of Dhul Hijjah is a day of Tashreeq, so it is left out. */
export function isAyyamAlBid(date: Pick<HijriDate, 'day' | 'monthNumber'>): boolean {
  if (date.day < 13 || date.day > 15) return false;
  if (date.monthNumber === 12 && date.day === 13) return false;
  return true;
}

export function formatCountdown(ms: number): string {
  if (ms <= 0) return '-00:00';
  const totalSeconds = Math.floor(ms / 1000);
  const hours = Math.floor(totalSeconds / 3600);
  const minutes = Math.floor((totalSeconds % 3600) / 60);
  return '-' + String(hours).padStart(2, '0') + ':' + String(minutes).padStart(2, '0');
}

const PHASE_LABELS: Record<IslamicPhaseId, string> = {
  maghrib_to_isha: 'Maghrib → Isha',
  isha_to_last_third: 'Isha',
  midnight_to_last_third: '',
  last_third_to_fajr: 'Isha',
  fajr_to_sunrise: 'Fajr → Shuruq',
  sunrise_to_dhuhr: 'Shuruq → Dhuhr',
  dhuhr_to_asr: 'Dhuhr → Asr',
  asr_to_maghrib: 'Asr → Maghrib',
};

export function formatPhase(phase: IslamicPhaseId): string {
  return PHASE_LABELS[phase];
}

const PERIOD_NAMES: Record<IslamicPhaseId, string> = {
  maghrib_to_isha: 'Maghrib',
  isha_to_last_third: 'Isha',
  midnight_to_last_third: '',
  last_third_to_fajr: 'Last 3rd',
  fajr_to_sunrise: 'Fajr',
  sunrise_to_dhuhr: 'Duha',
  dhuhr_to_asr: 'Dhuhr',
  asr_to_maghrib: 'Asr',
};

export function formatCurrentPeriod(phase: IslamicPhaseId): string {
  return PERIOD_NAMES[phase];
}

/** Display name for current sector: Jumu'ah on Fri (Duha and Dhuhr). Istiwa stays Istiwa, including Friday. */
export function getSectorDisplayName(
  now: Date,
  currentPhase: IslamicPhaseId,
  timeline: { duhaStart: Date; dhuhr: Date },
  timeZone?: string,
): string {
  const isFriday = timeZone ? isFridayInTimeZone(now, timeZone) : now.getDay() === 5;
  if (currentPhase === 'dhuhr_to_asr' && isFriday) return "Jumu'ah";
  if (currentPhase !== 'sunrise_to_dhuhr') return formatCurrentPeriod(currentPhase);
  const sub = getSunriseToDhuhrSubPeriod(now, timeline.duhaStart, timeline.dhuhr);
  if (sub === 'sunrise') return 'Shuruq';
  if (isFriday && sub === 'duha') return "Jumu'ah";
  return sub === 'duha' ? 'Duha' : 'Istiwa';
}

export type SunriseToDhuhrSubPeriod = 'sunrise' | 'duha' | 'midday';

/** Sub-period within sunrise_to_dhuhr: SUNRISE (until Duha start), DUHA (until 5 min before Dhuhr), MIDDAY (last 5 min) */
export function getSunriseToDhuhrSubPeriod(
  now: Date,
  duhaStart: Date,
  dhuhr: Date,
): SunriseToDhuhrSubPeriod {
  const t = now.getTime();
  const duhaEnd = dhuhr.getTime() - 5 * 60 * 1000;
  if (t < duhaStart.getTime()) return 'sunrise';
  if (t >= duhaEnd) return 'midday';
  return 'duha';
}

const TRANSITION_LABELS: Record<string, string> = {
  isha: 'Isha',
  last_third_start: '2/3',
  fajr: 'Fajr',
  sunrise: 'Shuruq',
  dhuhr: 'Dhuhr',
  asr: 'Asr',
  maghrib: 'Maghrib',
};

export function formatTransition(id: string): string {
  return TRANSITION_LABELS[id] ?? id;
}
