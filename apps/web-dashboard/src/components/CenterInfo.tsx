import {
  formatHijriDateParts,
  getSectorDisplayName,
  isAyyamAlBid,
  type ComputedIslamicDay,
} from '@islamic-day-dial/core';
import { currentLanguage, holeDateLine, monthNeedsCompact, sectorRing, t } from '../lib/locale';

type Props = {
  snapshot: ComputedIslamicDay;
  now: Date;
  timezone: string;
  onPeriodSelect?: () => void;
  isPeriodSelected?: boolean;
  onWhiteDaysSelect?: () => void;
  isWhiteDaysSelected?: boolean;
  /** Phone site: the Hijri date opens the months page. Desktop already shows that page beside the dial. */
  onMonthsSelect?: () => void;
};

function eidHeadingFromHijri(hijri: { day: number; monthNumber: number }): string | null {
  if (hijri.monthNumber === 10 && hijri.day === 1) return sectorRing('Eid al-Fitr');
  if (hijri.monthNumber === 12 && hijri.day === 10) return sectorRing('Eid al-Adha');
  return null;
}

/** On Eid, the sector title is hidden during Duha and Dhuhr. Istiwa stays visible above the holiday name. */
const EID_SUPPRESSED_SECTOR_LABELS = new Set(['Duha', 'Dhuhr', "Jumu'ah"]);

export function CenterInfo({
  snapshot,
  now,
  timezone,
  onPeriodSelect,
  isPeriodSelected = false,
  onWhiteDaysSelect,
  isWhiteDaysSelected = false,
  onMonthsSelect,
}: Props) {
  const periodLabel = getSectorDisplayName(
    now,
    snapshot.currentPhase,
    { duhaStart: snapshot.timeline.duhaStart, dhuhr: snapshot.timeline.dhuhr },
    timezone,
  );

  const dateParts = formatHijriDateParts(snapshot.hijriDate);
  const language = currentLanguage();
  const eidHeading = dateParts.isEid ? eidHeadingFromHijri(snapshot.hijriDate) : null;

  const suppressSectorOnEid = Boolean(eidHeading && periodLabel && EID_SUPPRESSED_SECTOR_LABELS.has(periodLabel));
  const showSectorRow = !suppressSectorOnEid;
  const sectorLabel = showSectorRow && periodLabel ? sectorRing(periodLabel) : '';

  const periodContent = sectorLabel ? (
    <span className="current-period-subsectors">{sectorLabel}</span>
  ) : null;

  const dayMonthDisplay = holeDateLine(snapshot.hijriDate.day, snapshot.hijriDate.monthNumber, language);
  const useCompactDayMonthSize = eidHeading
    ? eidHeading.length >= 14
    : monthNeedsCompact(snapshot.hijriDate.monthNumber, language);

  const jumuahSectorClass = showSectorRow && periodLabel === "Jumu'ah" ? ' current-period--jumuah' : '';
  const longSectorClass = sectorLabel.length >= 15 ? ' current-period-long' : '';
  const periodClassName = `current-period center-info-first sector-block${jumuahSectorClass}${longSectorClass}${!periodContent ? ' current-period-empty' : ''}${onPeriodSelect && showSectorRow ? ' current-period-clickable' : ''}${isPeriodSelected && showSectorRow ? ' is-selected' : ''}`;

  const dateFirstLineClass = eidHeading
    ? 'hijri-date hijri-date-sector-style hijri-eid-title eid-date'
    : `hijri-date hijri-date-sector-style${useCompactDayMonthSize ? ' hijri-date-compact' : ''}`;

  const dateBlockClass = `center-date date-block hijri-date-pair${onPeriodSelect && suppressSectorOnEid ? ' center-date-clickable' : ''}${isPeriodSelected && suppressSectorOnEid ? ' is-selected' : ''}`;

  const dateInner = (
    <>
      <div className={dateFirstLineClass} lang={language} dir="auto">{eidHeading ?? dayMonthDisplay}</div>
      <div className={`hijri-year hijri-year-sector-style${eidHeading ? ' eid-date' : ''}`}>{dateParts.year}</div>
    </>
  );
  const monthsClickable = Boolean(onMonthsSelect) && !(suppressSectorOnEid && onPeriodSelect);
  const dateLines = monthsClickable ? (
    <button
      type="button"
      className="hijri-date-button"
      aria-label={t('hijriMonths')}
      onClick={(event) => {
        event.stopPropagation();
        onMonthsSelect?.();
      }}
    >
      {dateInner}
    </button>
  ) : (
    dateInner
  );

  return (
    <div className="center-info center-info-abs">
      {showSectorRow &&
        (onPeriodSelect ? (
          <button
            type="button"
            className={periodClassName}
            lang={language}
            dir="auto"
            onClick={(event) => {
              event.stopPropagation();
              onPeriodSelect();
            }}
          >
            {periodContent || '\u00A0'}
          </button>
        ) : (
          <div className={periodClassName} lang={language} dir="auto">
            {periodContent || '\u00A0'}
          </div>
        ))}

      {!showSectorRow && eidHeading && (
        <div
          className="current-period center-info-first sector-block current-period-empty center-info-eid-sector-spacer"
          aria-hidden
        >
          {'\u00A0'}
        </div>
      )}

      {suppressSectorOnEid && onPeriodSelect ? (
        <button
          type="button"
          className={dateBlockClass}
          onClick={(event) => {
            event.stopPropagation();
            onPeriodSelect();
          }}
        >
          {dateInner}
        </button>
      ) : (
        <div className={dateBlockClass}>
          {dateLines}
          {isAyyamAlBid(snapshot.hijriDate) && onWhiteDaysSelect && (
            <button
              type="button"
              className={`current-period ayyam-al-bid current-period-clickable${isWhiteDaysSelected ? ' is-selected' : ''}`}
              lang={language}
              dir="auto"
              onClick={(event) => {
                event.stopPropagation();
                onWhiteDaysSelect();
              }}
            >
              <span className="current-period-subsectors" lang={language} dir="auto">{sectorRing('Ayyam al-Bid')}</span>
            </button>
          )}
        </div>
      )}
    </div>
  );
}
