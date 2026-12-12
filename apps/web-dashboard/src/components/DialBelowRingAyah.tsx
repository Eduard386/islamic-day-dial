import { currentLanguage, t } from '../lib/locale';

/** Above the dial: Jibril taught the prayer times. The same sentence used to sit under the ring. */
export function DialBelowRingAyah() {
  const lang = currentLanguage();
  return (
    <aside className="dial-below-ring-ayah">
      <p className="dial-below-ring-ayah__text" dir="auto" lang={lang}>
        {t('observeNote')}
      </p>
    </aside>
  );
}
