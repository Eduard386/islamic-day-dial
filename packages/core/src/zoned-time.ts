/**
 * The city's wall clock, as a Date whose local calendar fields match that timezone.
 * Its timestamp is not the real instant. Use it for the civil day (prayer date, Hijri day, weekday),
 * and keep the original Date for comparisons with prayer instants.
 */
export function zonedCivilDate(now: Date, timeZone: string): Date {
  try {
    const parts = new Intl.DateTimeFormat('en-US', {
      timeZone,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
      hourCycle: 'h23',
    }).formatToParts(now);
    const value = (type: Intl.DateTimeFormatPartTypes) =>
      Number(parts.find((part) => part.type === type)?.value);
    const hour = value('hour');
    return new Date(
      value('year'),
      value('month') - 1,
      value('day'),
      hour === 24 ? 0 : hour,
      value('minute'),
      value('second'),
    );
  } catch {
    return now;
  }
}

export function isFridayInTimeZone(now: Date, timeZone: string): boolean {
  try {
    return new Intl.DateTimeFormat('en-US', { timeZone, weekday: 'short' }).format(now) === 'Fri';
  } catch {
    return now.getDay() === 5;
  }
}
