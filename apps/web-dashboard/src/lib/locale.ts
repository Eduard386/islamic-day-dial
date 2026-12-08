import uiAr from '../../../../packages/i18n/resources/ui-ar.json';
import uiBn from '../../../../packages/i18n/resources/ui-bn.json';
import uiEn from '../../../../packages/i18n/resources/ui-en.json';
import uiFr from '../../../../packages/i18n/resources/ui-fr.json';
import uiId from '../../../../packages/i18n/resources/ui-id.json';
import uiFa from '../../../../packages/i18n/resources/ui-fa.json';
import uiMs from '../../../../packages/i18n/resources/ui-ms.json';
import uiRu from '../../../../packages/i18n/resources/ui-ru.json';
import uiTr from '../../../../packages/i18n/resources/ui-tr.json';
import uiUr from '../../../../packages/i18n/resources/ui-ur.json';
import scriptureAr from '../../../../packages/i18n/resources/scripture-ar.json';
import scriptureBn from '../../../../packages/i18n/resources/scripture-bn.json';
import scriptureFr from '../../../../packages/i18n/resources/scripture-fr.json';
import scriptureId from '../../../../packages/i18n/resources/scripture-id.json';
import scriptureFa from '../../../../packages/i18n/resources/scripture-fa.json';
import scriptureMs from '../../../../packages/i18n/resources/scripture-ms.json';
import scriptureRu from '../../../../packages/i18n/resources/scripture-ru.json';
import scriptureTr from '../../../../packages/i18n/resources/scripture-tr.json';
import scriptureUr from '../../../../packages/i18n/resources/scripture-ur.json';

export const SUPPORTED_LANGUAGES = ['ar', 'tr', 'id', 'ms', 'fa', 'ur', 'bn', 'fr', 'ru'] as const;

type Catalog = Record<string, string>;
type Passage = { text: string; notes: string; credit: string };

const UI: Record<string, Catalog> = {
  en: uiEn,
  ar: uiAr,
  tr: uiTr,
  id: uiId,
  ms: uiMs,
  fa: uiFa,
  ur: uiUr,
  bn: uiBn,
  fr: uiFr,
  ru: uiRu,
};

const SCRIPTURE: Record<string, Record<string, Passage>> = {
  ar: scriptureAr,
  tr: scriptureTr,
  id: scriptureId,
  ms: scriptureMs,
  fa: scriptureFa,
  ur: scriptureUr,
  bn: scriptureBn,
  fr: scriptureFr,
  ru: scriptureRu,
};

export function resolveLanguage(languages?: readonly string[]): string {
  const list = languages ?? (typeof navigator === 'undefined' ? ['en'] : navigator.languages);
  for (const tag of list) {
    const base = tag.toLowerCase().split('-')[0] ?? 'en';
    if (base === 'en') return 'en';
    if ((SUPPORTED_LANGUAGES as readonly string[]).includes(base)) return base;
  }
  return 'en';
}

/** A language prefix such as /ru/ wins over the device language, so each public URL stays in one language. */
export function languageFromPath(pathname?: string): string | null {
  const path = pathname ?? (typeof location === 'undefined' ? '' : location.pathname);
  const segment = path.split('/').filter(Boolean)[0]?.toLowerCase() ?? '';
  if ((SUPPORTED_LANGUAGES as readonly string[]).includes(segment)) return segment;
  return null;
}

export function currentLanguage(): string {
  return languageFromPath() ?? resolveLanguage();
}

export function translate(language: string, key: string): string {
  return UI[language]?.[key] ?? UI.en[key] ?? key;
}

export function t(key: string): string {
  return translate(currentLanguage(), key);
}

/** English titles stay the keys used by the dial. Display names live in the catalogs. */
const SECTOR_KEYS: Record<string, string> = {
  Fajr: 'sector.fajr',
  Shuruq: 'sector.shuruq',
  Duha: 'sector.duha',
  Istiwa: 'sector.istiwa',
  Dhuhr: 'sector.dhuhr',
  Asr: 'sector.asr',
  Maghrib: 'sector.maghrib',
  Isha: 'sector.isha',
  'Last 3rd': 'sector.lastThird',
  "Jumu'ah": 'sector.jumuah',
  'Eid al-Fitr': 'sector.eidFitr',
  'Eid al-Adha': 'sector.eidAdha',
  'EID AL-FITR': 'sector.eidFitr',
  'EID AL-ADHA': 'sector.eidAdha',
  'Ayyam al-Bid': 'sector.ayyamAlBid',
};

const UNCASED_LANGUAGES = new Set(['ar', 'fa', 'ur', 'bn']);

function labelLocale(language: string): string {
  return language === 'en' ? 'en' : language;
}

export function sectorProse(name: string, language = currentLanguage()): string {
  const key = SECTOR_KEYS[name];
  if (!key) return name;
  const value = translate(language, key);
  return value === key ? name : value;
}

/** Ring and footnote labels are shown in capitals. Turkish İ/ı must be uppercased with a Turkish locale. */
export function sectorRing(name: string, language = currentLanguage()): string {
  const prose = sectorProse(name, language);
  if (UNCASED_LANGUAGES.has(language)) return prose;
  return prose.toLocaleUpperCase(labelLocale(language));
}

/** Day and month in the dial hole. English keeps the existing Latin month names. */
export function holeDateLine(day: number, monthNumber: number, language = currentLanguage()): string {
  const month = hijriMonthName(monthNumber - 1, language);
  const line = `${day} ${month}`;
  if (UNCASED_LANGUAGES.has(language)) return line;
  return line.toLocaleUpperCase(labelLocale(language));
}

/** Long month names use the smaller hole size. The English threshold matches Jumada and Rabi. */
export function monthNeedsCompact(monthNumber: number, language = currentLanguage()): boolean {
  return hijriMonthName(monthNumber - 1, language).length >= 13;
}

/** Hijri month list. Index 0 is Muharram. English keeps the existing Latin names. */
export function hijriMonthName(index: number, language = currentLanguage()): string {
  return translate(language, `month.${index + 1}`);
}

/** Longer phrases first, so a grade is not partly rewritten as a collection name. */
const SOURCE_PHRASES: ReadonlyArray<readonly [string, string]> = [
  ['Sahih (Al-Albani)', 'source.sahihAlbani'],
  ['Sunan Abi Dawud', 'source.abudawud'],
  ['Sahih al-Bukhari', 'source.bukhari'],
  ['Jami` at-Tirmidhi', 'source.tirmidhi'],
  ["Sunan an-Nasa'i", 'source.nasai'],
  ['Sahih Muslim', 'source.muslim'],
  ['Hadith', 'source.hadith'],
  ['Hasan', 'source.hasan'],
];

/** Transcription of the collection name in a dalil source line. The number stays. */
export function localizeSourceLine(source: string, language = currentLanguage()): string {
  return SOURCE_PHRASES.reduce(
    (text, [phrase, key]) => text.split(phrase).join(translate(language, key)),
    source,
  );
}

export function textWithPublished(fallback: string, id: string): string {
  const language = currentLanguage();
  if (language === 'en') return fallback;
  // The Arabic matn is already on screen. A second line would only repeat it.
  if (language === 'ar') return '';
  const passage = SCRIPTURE[language]?.[id];
  if (!passage?.text) return fallback;
  return [passage.text, passage.notes].filter((part) => part.length > 0).join('\n\n');
}
