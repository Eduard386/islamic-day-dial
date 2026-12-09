import type { ComputedIslamicDay } from '@islamic-day-dial/core';
import { forwardRef } from 'react';
import { WEB_INSIGHT_AYAH_AR, WEB_INSIGHT_AYAH_EN } from '../content/desktopContent';
import { currentLanguage, hijriMonthName, t, textWithPublished } from '../lib/locale';

type Props = {
  snapshot: ComputedIslamicDay;
};

/** The four sacred months: Muharram, Rajab, Dhul-Qa'dah, Dhul-Hijjah. */
const SACRED_HIJRI_MONTHS = new Set([1, 7, 11, 12]);

function DesktopMonthsOrnament() {
  return (
    <div className="desktop-months-ornament" aria-hidden>
      <span className="desktop-months-ornament-line" />
      <span className="desktop-months-ornament-dot" />
      <img
        className="desktop-months-ornament-rosette"
        src={`${import.meta.env.BASE_URL}hijri-ornament-divider.png`}
        alt=""
        width={28}
        height={28}
        decoding="async"
      />
      <span className="desktop-months-ornament-dot" />
      <span className="desktop-months-ornament-line" />
    </div>
  );
}

export const DesktopMonthsRail = forwardRef<HTMLElement, Props>(function DesktopMonthsRail(
  { snapshot },
  ref,
) {
  const currentMonthIndex = Math.max(0, snapshot.hijriDate.monthNumber - 1);
  const monthAyahTranslation = textWithPublished(WEB_INSIGHT_AYAH_EN, 'quran.9.36');

  return (
    <aside ref={ref} className="desktop-months-rail">
      <div className="desktop-months-stack">
        <p className="desktop-months-ayah" dir="rtl" lang="ar">
          {WEB_INSIGHT_AYAH_AR}
        </p>
        {monthAyahTranslation ? (
          <p className="desktop-months-translation" dir="auto" lang={currentLanguage()}>
            {monthAyahTranslation}
          </p>
        ) : null}
        <DesktopMonthsOrnament />
        <p className="desktop-months-section-label">{t('hijriMonths')}</p>
        <ol className="desktop-months-list">
          {Array.from({ length: 12 }, (_, index) => (
            <li
              key={index}
              className={`desktop-month-item${index === currentMonthIndex ? ' is-active' : ''}${SACRED_HIJRI_MONTHS.has(index + 1) ? ' is-sacred' : ''}`}
            >
              <span className="desktop-month-index">{String(index + 1).padStart(2, '0')}</span>
              <span className="desktop-month-name" lang={currentLanguage()} dir="auto">
                <span className="desktop-month-name-text">{hijriMonthName(index)}</span>
              </span>
            </li>
          ))}
        </ol>
      </div>
    </aside>
  );
});
