import { describe, expect, it } from 'vitest';
import uiAr from '../../../../../packages/i18n/resources/ui-ar.json';
import uiBn from '../../../../../packages/i18n/resources/ui-bn.json';
import uiEn from '../../../../../packages/i18n/resources/ui-en.json';
import uiFr from '../../../../../packages/i18n/resources/ui-fr.json';
import uiId from '../../../../../packages/i18n/resources/ui-id.json';
import uiFa from '../../../../../packages/i18n/resources/ui-fa.json';
import uiMs from '../../../../../packages/i18n/resources/ui-ms.json';
import uiRu from '../../../../../packages/i18n/resources/ui-ru.json';
import uiTr from '../../../../../packages/i18n/resources/ui-tr.json';
import uiUr from '../../../../../packages/i18n/resources/ui-ur.json';
import {
  hijriMonthName,
  holeDateLine,
  monthNeedsCompact,
  languageFromPath,
  localizeSourceLine,
  resolveLanguage,
  sectorProse,
  sectorRing,
  textWithPublished,
  translate,
} from '../locale';

const catalogs = { ar: uiAr, tr: uiTr, id: uiId, ms: uiMs, fa: uiFa, ur: uiUr, bn: uiBn, fr: uiFr, ru: uiRu };

describe('locale catalogs', () => {
  it('gives every language the same keys as English', () => {
    const englishKeys = Object.keys(uiEn).sort();
    for (const [code, catalog] of Object.entries(catalogs)) {
      expect(Object.keys(catalog).sort(), code).toEqual(englishKeys);
    }
  });

  it('keeps the English Fajr cue and Dhuhr solar-noon line', () => {
    expect(uiEn['cue.fajr']).toBe('If the sky is brightening, it is Fajr time.');
    expect(uiEn['technical.dhuhr.start']).toContain('solar noon (zawal)');
    expect(uiEn['notification.fajr']).toBe('Fajr. Check the horizon');
  });

  it('follows the first matching system language', () => {
    expect(resolveLanguage(['en-TR', 'ru-TR'])).toBe('en');
    expect(resolveLanguage(['tr-TR', 'en'])).toBe('tr');
    expect(resolveLanguage(['ar-SA', 'en'])).toBe('ar');
    expect(resolveLanguage(['ms-MY', 'en'])).toBe('ms');
    expect(resolveLanguage(['fa-IR', 'en'])).toBe('fa');
    expect(resolveLanguage(['ur-PK'])).toBe('ur');
    expect(resolveLanguage(['de-DE'])).toBe('en');
    expect(languageFromPath('/ru/')).toBe('ru');
    expect(languageFromPath('/fa')).toBe('fa');
    expect(languageFromPath('/')).toBeNull();
    expect(languageFromPath('/download')).toBeNull();
  });

  it('uses each language’s sector names and keeps the English titles', () => {
    expect(translate('ru', 'cue.fajr')).toContain('Фаджра');
    expect(translate('tr', 'cue.dhuhr')).toContain('Öğle');
    expect(translate('tr', 'cue.asr')).toContain('İkindi');
    expect(sectorProse('Asr', 'tr')).toBe('İkindi');
    expect(sectorRing('Asr', 'tr')).toBe('İKİNDİ');
    expect(sectorRing('Dhuhr', 'tr')).toBe('ÖĞLE');
    expect(sectorRing('Isha', 'tr')).toBe('YATSI');
    expect(sectorProse('Asr', 'en')).toBe('Asr');
    expect(sectorRing('Asr', 'en')).toBe('ASR');
    expect(sectorRing('Eid al-Fitr', 'en')).toBe('EID AL-FITR');
    expect(sectorProse('Asr', 'ru')).toBe('Аср');
    expect(sectorRing('Last 3rd', 'ru')).toBe('ПОСЛЕДНЯЯ ТРЕТЬ');
    expect(sectorProse('Fajr', 'ar')).toBe('الفجر');
    expect(sectorRing('Fajr', 'ar')).toBe('الفجر');
  });

  it('transcribes Hijri months and hadith collections', () => {
    expect(hijriMonthName(0, 'en')).toBe('Muharram');
    expect(hijriMonthName(0, 'ru')).toBe('Мухаррам');
    expect(hijriMonthName(0, 'ms')).toBe('Muharam');
    expect(hijriMonthName(0, 'fa')).toBe('محرم');
    expect(hijriMonthName(11, 'fa')).toBe('ذی‌الحجه');
    expect(localizeSourceLine("Sunan an-Nasa'i 2345", 'fa')).toBe('سنن النسائی 2345');
    expect(localizeSourceLine('Sunan Abi Dawud, Hadith 393', 'fa')).toBe('سنن ابی‌داود, حدیث 393');
    expect(localizeSourceLine("Sunan an-Nasa'i 2345", 'ms')).toBe("Sunan an-Nasa'i 2345");
    expect(localizeSourceLine('Sunan Abi Dawud, Hadith 393', 'ms')).toBe("Sunan Abu Daud, Hadis 393");
    expect(holeDateLine(1, 10, 'en')).toBe('1 SHAWWAL');
    expect(holeDateLine(14, 6, 'ru')).toBe('14 ДЖУМАДА АС-САНИ');
    expect(monthNeedsCompact(6, 'en')).toBe(true);
    expect(monthNeedsCompact(10, 'en')).toBe(false);
    expect(monthNeedsCompact(12, 'en')).toBe(false);
    expect(hijriMonthName(8, 'tr')).toBe('Ramazan');
    expect(hijriMonthName(11, 'ar')).toBe('ذُو الْحِجَّة');
    expect(localizeSourceLine("Sunan an-Nasa'i 2345", 'ru')).toBe('Сунан ан-Насаи 2345');
    expect(localizeSourceLine('Sunan Abi Dawud, Hadith 393', 'en')).toBe('Sunan Abi Dawud, Hadith 393');
    expect(localizeSourceLine('Sunan Abi Dawud 2449 · Sahih (Al-Albani)', 'ru')).toBe(
      'Сунан Абу Дауд 2449 · Сахих (аль-Албани)',
    );
  });

  it('omits the translation line when the interface is Arabic', () => {
    const previous = globalThis.navigator;
    Object.defineProperty(globalThis, 'navigator', {
      configurable: true,
      value: { languages: ['ar-SA'] },
    });
    try {
      expect(textWithPublished('Indeed, the number of months', 'quran.9.36')).toBe('');
    } finally {
      Object.defineProperty(globalThis, 'navigator', { configurable: true, value: previous });
    }
  });
});
