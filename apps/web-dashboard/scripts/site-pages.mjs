/** One public URL per interface language. English stays at the site root. */

export const SITE = 'https://islamicdaydial.com';

export const PAGES = {
  en: {
    htmlLang: 'en',
    ogLocale: 'en_US',
    title: 'Islamic Day Dial — the day from Maghrib to Maghrib',
    description:
      'The Islamic day on one dial, from Maghrib to Maghrib. Prayer times for your location, the Hijri date, and the sign to look for. For iPhone, Apple Watch, and a Home Screen widget.',
  },
  ar: {
    htmlLang: 'ar',
    ogLocale: 'ar_SA',
    title: 'Islamic Day Dial — اليوم من المغرب إلى المغرب',
    description:
      'اليوم الإسلامي على قرص واحد، من المغرب إلى المغرب. أوقات الصلاة لموقعك، والتاريخ الهجري، والعلامة التي تُراقَب. لـ iPhone وApple Watch وودجت الشاشة الرئيسية.',
  },
  tr: {
    htmlLang: 'tr',
    ogLocale: 'tr_TR',
    title: 'Islamic Day Dial — İslam günü akşamdan akşama',
    description:
      'İslam günü tek kadranda, akşamdan akşama. Bulunduğunuz konuma göre namaz vakitleri, hicrî tarih ve bakılacak işaret. iPhone, Apple Watch ve ana ekran widget’ı için.',
  },
  id: {
    htmlLang: 'id',
    ogLocale: 'id_ID',
    title: 'Islamic Day Dial — hari Islam dari Maghrib ke Maghrib',
    description:
      'Hari Islam dalam satu dial, dari Maghrib ke Maghrib. Waktu salat untuk lokasi Anda, tanggal Hijriah, dan tanda yang dilihat. Untuk iPhone, Apple Watch, dan widget Layar Utama.',
  },
  ms: {
    htmlLang: 'ms',
    ogLocale: 'ms_MY',
    title: 'Islamic Day Dial — hari Islam dari Maghrib ke Maghrib',
    description:
      'Hari Islam pada satu dail, dari Maghrib ke Maghrib. Waktu solat untuk lokasi anda, tarikh Hijrah, dan tanda yang perlu diperhatikan. Untuk iPhone, Apple Watch, dan widget skrin Utama.',
  },
  fa: {
    htmlLang: 'fa',
    ogLocale: 'fa_IR',
    title: 'Islamic Day Dial — روز اسلامی از مغرب تا مغرب',
    description:
      'روز اسلامی روی یک صفحه، از مغرب تا مغرب. اوقات نماز برای مکان شما، تاریخ هجری، و نشانه‌ای که باید دید. برای iPhone، Apple Watch و ویجت صفحهٔ اصلی.',
  },
  ur: {
    htmlLang: 'ur',
    ogLocale: 'ur_PK',
    title: 'Islamic Day Dial — اسلامی دن مغرب سے مغرب تک',
    description:
      'اسلامی دن ایک ڈائل پر، مغرب سے مغرب تک۔ آپ کے مقام کے لیے نماز کے اوقات، ہجری تاریخ، اور وہ نشان جسے دیکھنا ہے۔ iPhone، Apple Watch اور ہوم اسکرین ویجٹ کے لیے۔',
  },
  bn: {
    htmlLang: 'bn',
    ogLocale: 'bn_BD',
    title: 'Islamic Day Dial — মাগরিব থেকে মাগরিব পর্যন্ত ইসলামি দিন',
    description:
      'এক ডায়ালে ইসলামি দিন, মাগরিব থেকে মাগরিব। আপনার অবস্থানের নামাজের সময়, হিজরি তারিখ, এবং যে চিহ্ন দেখতে হবে। iPhone, Apple Watch ও হোম স্ক্রিন উইজেটের জন্য।',
  },
  fr: {
    htmlLang: 'fr',
    ogLocale: 'fr_FR',
    title: 'Islamic Day Dial — le jour islamique, du Maghrib au Maghrib',
    description:
      'Le jour islamique sur un seul cadran, de Maghrib à Maghrib. Horaires de prière selon votre lieu, date hégirienne et signe à observer. Pour iPhone, Apple Watch et le widget d’écran d’accueil.',
  },
  ru: {
    htmlLang: 'ru',
    ogLocale: 'ru_RU',
    title: 'Islamic Day Dial — исламский день от Maghrib до Maghrib',
    description:
      'Исламский день на одном циферблате, от Maghrib до Maghrib. Время намаза для вашего места, дата хиджры и знак, на который смотреть. Для iPhone, Apple Watch и виджета домашнего экрана.',
  },
};

export const PAGE_CODES = Object.keys(PAGES);

export function pageUrl(code) {
  return code === 'en' ? `${SITE}/` : `${SITE}/${code}/`;
}

export function languageFromPath(pathname) {
  const segment = pathname.split('/').filter(Boolean)[0]?.toLowerCase() ?? '';
  if (segment !== 'en' && Object.prototype.hasOwnProperty.call(PAGES, segment)) return segment;
  return null;
}

function escapeAttr(value) {
  return value
    .replaceAll('&', '&amp;')
    .replaceAll('"', '&quot;')
    .replaceAll('<', '&lt;');
}

function escapeText(value) {
  return value.replaceAll('&', '&amp;').replaceAll('<', '&lt;');
}

function hreflangBlock() {
  const links = PAGE_CODES.map(
    (code) => `    <link rel="alternate" hreflang="${PAGES[code].htmlLang}" href="${pageUrl(code)}" />`,
  );
  links.push(`    <link rel="alternate" hreflang="x-default" href="${pageUrl('en')}" />`);
  return links.join('\n');
}

export function renderPage(html, code) {
  const page = PAGES[code];
  if (!page) throw new Error(`Unknown page language: ${code}`);
  const url = pageUrl(code);
  let next = html;
  next = next.replace(/<html lang="[^"]*">/, `<html lang="${page.htmlLang}">`);
  next = next.replace(/<title>[^<]*<\/title>/, `<title>${escapeText(page.title)}</title>`);
  next = next.replace(
    /(<meta\s+name="description"\s+content=")[^"]*(")/,
    `$1${escapeAttr(page.description)}$2`,
  );
  next = next.replace(/(<link rel="canonical" href=")[^"]*(")/, `$1${url}$2`);
  next = next.replace(/(<meta property="og:title" content=")[^"]*(")/, `$1${escapeAttr(page.title)}$2`);
  next = next.replace(
    /(<meta\s+property="og:description"\s+content=")[^"]*(")/,
    `$1${escapeAttr(page.description)}$2`,
  );
  next = next.replace(/(<meta property="og:url" content=")[^"]*(")/, `$1${url}$2`);
  next = next.replace(/(<meta property="og:locale" content=")[^"]*(")/, `$1${page.ogLocale}$2`);
  next = next.replace(/(<meta name="twitter:title" content=")[^"]*(")/, `$1${escapeAttr(page.title)}$2`);
  next = next.replace(
    /(<meta\s+name="twitter:description"\s+content=")[^"]*(")/,
    `$1${escapeAttr(page.description)}$2`,
  );
  next = next.replace(/"url": "https:\/\/islamicdaydial\.com\/(?:[a-z]{2}\/)?"/, `"url": "${url}"`);
  next = next.replace(/"inLanguage": "[^"]*",\n/, '');
  next = next.replace(
    /"description": "[^"]*"/,
    `"inLanguage": "${page.htmlLang}",\n        "description": ${JSON.stringify(page.description)}`,
  );
  if (next.includes('rel="alternate"')) {
    next = next.replace(/\s*<link rel="alternate" hreflang="[^"]*" href="[^"]*" \/>/g, '');
  }
  next = next.replace(/\n[ \t]*<\/head>/, `\n${hreflangBlock()}\n  </head>`);
  next = next.replace(
    /(<noscript>\s*<p>)[\s\S]*?(<\/p>)/,
    `$1${escapeText(page.description)}$2`,
  );
  next = next.replace(
    /<section id="site-summary"[\s\S]*?<\/section>/,
    `<section id="site-summary" class="site-summary" lang="${page.htmlLang}" dir="auto">\n      <p>${escapeText(page.description)}</p>\n    </section>`,
  );
  return next;
}

export function renderSitemap() {
  const urls = PAGE_CODES.map((code) => `  <url>\n    <loc>${pageUrl(code)}</loc>\n  </url>`).join('\n');
  return `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls}\n</urlset>\n`;
}
