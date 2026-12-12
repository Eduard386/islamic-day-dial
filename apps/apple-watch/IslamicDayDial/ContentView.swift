import CoreText
import SwiftUI
import UIKit

private let DIAL_VERTICAL_GAP: CGFloat = 18
private let DIAL_SECTION_HEIGHT: CGFloat = 436
/// Horizontal inset on the home `ZStack` (must match `.padding(.horizontal, …)` on that stack).
private let PHONE_HOME_EDGE_INSET: CGFloat = 20
/// Nudges the home dial slightly upward; post-ring guidance uses the same offset so layout stays aligned.
private let PHONE_HOME_DIAL_UP_SHIFT: CGFloat = 18

private func phoneHomeDialOuterDiameter(contentWidth: CGFloat) -> CGFloat {
    min(max(contentWidth - 8, 0), DIAL_SECTION_HEIGHT) * 1.28
}
private let MS_PER_HOUR: Int64 = 3_600_000
private let MS_PER_DAY: Int64 = 24 * MS_PER_HOUR
private let PHONE_PRIMARY_TRANSITION_DURATION = 0.6
private let PHONE_DATE_INFO_SCALE: CGFloat = 1.25
private let PHONE_TEXT_GLOW_PULSE_DURATION = 3.0
let PHONE_READING_TINT = Color(red: 0.84, green: 0.81, blue: 0.75)
private let PHONE_SACRED_WHITE = Color(red: 0.918, green: 0.898, blue: 0.84)
private let PHONE_SOFT_WHITE = Color(red: 0.83, green: 0.8, blue: 0.75)
private let PHONE_MUTED_META = Color(red: 0.62, green: 0.592, blue: 0.556)
private let PHONE_ANTIQUE_GOLD = Color(red: 0.705, green: 0.552, blue: 0.262)
private let PHONE_SCREEN_TITLE = PHONE_SACRED_WHITE
private let PHONE_PANEL_STROKE = Color(red: 0.82, green: 0.76, blue: 0.66).opacity(0.045)
private let PHONE_PANEL_HIGHLIGHT = Color(red: 0.9, green: 0.84, blue: 0.74).opacity(0.028)
private let PHONE_PANEL_SHADOW = Color(red: 0.02, green: 0.016, blue: 0.012).opacity(0.18)
private let PHONE_PANEL_RADIUS: CGFloat = 20
private let PHONE_PANEL_HORIZONTAL_PADDING: CGFloat = 24
private let PHONE_PANEL_VERTICAL_PADDING: CGFloat = 22
private let PHONE_SECONDARY_SCREEN_OFFSET: CGFloat = 18
private let PHONE_DUST_TINT = Color(red: 0.23, green: 0.18, blue: 0.13)
private let PHONE_DRY_SHADE = Color(red: 0.06, green: 0.05, blue: 0.04)
private let PHONE_INSIGHT_AYAH_AR = "إِنَّ عِدَّةَ الشُّهُورِ عِنْدَ اللَّهِ اثْنَا عَشَرَ شَهْرًا فِي كِتَابِ اللَّهِ يَوْمَ خَلَقَ السَّمَاوَاتِ وَالْأَرْضَ مِنْهَا أَرْبَعَةٌ حُرُمٌ"
private let PHONE_INSIGHT_AYAH_EN = "\"Indeed, the number of months ordained by Allah is twelve—in Allah’s Record since the day He created the heavens and the earth—of which four are sacred.\" [9:36]"
private let PHONE_JIBRIL_GROUP_ONE: Set<String> = ["Dhuhr", "Asr", "Maghrib", "Isha", "Fajr"]
private let PHONE_JIBRIL_GROUP_TWO: Set<String> = ["Shuruq", "Duha", "Istiwa"]
private let PHONE_JIBRIL_HADITH_AR = "قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ ‏ \"‏ أَمَّنِي جِبْرِيلُ عَلَيْهِ السَّلاَمُ عِنْدَ الْبَيْتِ مَرَّتَيْنِ فَصَلَّى بِيَ الظُّهْرَ حِينَ زَالَتِ الشَّمْسُ وَكَانَتْ قَدْرَ الشِّرَاكِ وَصَلَّى بِيَ الْعَصْرَ حِينَ كَانَ ظِلُّهُ مِثْلَهُ وَصَلَّى بِيَ - يَعْنِي الْمَغْرِبَ - حِينَ أَفْطَرَ الصَّائِمُ وَصَلَّى بِيَ الْعِشَاءَ حِينَ غَابَ الشَّفَقُ وَصَلَّى بِيَ الْفَجْرَ حِينَ حَرُمَ الطَّعَامُ وَالشَّرَابُ عَلَى الصَّائِمِ فَلَمَّا كَانَ الْغَدُ صَلَّى بِيَ الظُّهْرَ حِينَ كَانَ ظِلُّهُ مِثْلَهُ وَصَلَّى بِيَ الْعَصْرَ حِينَ كَانَ ظِلُّهُ مِثْلَيْهِ وَصَلَّى بِيَ الْمَغْرِبَ حِينَ أَفْطَرَ الصَّائِمُ وَصَلَّى بِيَ الْعِشَاءَ إِلَى ثُلُثِ اللَّيْلِ وَصَلَّى بِيَ الْفَجْرَ فَأَسْفَرَ ثُمَّ الْتَفَتَ إِلَىَّ فَقَالَ يَا مُحَمَّدُ هَذَا وَقْتُ الأَنْبِيَاءِ مِنْ قَبْلِكَ وَالْوَقْتُ مَا بَيْنَ هَذَيْنِ الْوَقْتَيْنِ ‏\"‏ ‏."
private let PHONE_JIBRIL_HADITH_EN = """
The Messenger of Allah (ﷺ) said: Gabriel (ﷺ) led me in prayer at the House (i.e. the Ka'bah). He prayed the noon prayer with me when the sun had passed the meridian to the extent of the thong of a sandal; he prayed the afternoon prayer with me when the shadow of everything was as long as itself; he prayed the sunset prayer with me when one who is fasting breaks the fast; he prayed the night prayer with me when the twilight had ended; and he prayed the dawn prayer with me when food and drink become forbidden to one who is keeping the fast.

On the following day he prayed the noon prayer with me when his shadow was as long as himself; he prayed the afternoon prayer with me when his shadow was twice as long as himself; he prayed the sunset prayer at the time when one who is fasting breaks the fast; he prayed the night prayer with me when about the third of the night had passed; and he prayed the dawn prayer with me when there was a fair amount of light.

Then turning to me he said: Muhammad, this is the time observed by the prophets before you, and the time is anywhere between two times.
"""
private let PHONE_ISHA_END_HADITH_AR = "عَنْ عَبْدِ اللَّهِ بْنِ عَمْرٍو، عَنِ النَّبِيِّ صلى الله عليه وسلم أَنَّهُ قَالَ ‏\"‏ وَقْتُ الظُّهْرِ مَا لَمْ تَحْضُرِ الْعَصْرُ وَوَقْتُ الْعَصْرِ مَا لَمْ تَصْفَرَّ الشَّمْسُ وَوَقْتُ الْمَغْرِبِ مَا لَمْ يَسْقُطْ فَوْرُ الشَّفَقِ وَوَقْتُ الْعِشَاءِ إِلَى نِصْفِ اللَّيْلِ وَوَقْتُ صَلاَةِ الْفَجْرِ مَا لَمْ تَطْلُعِ الشَّمْسُ ‏\"‏"
private let PHONE_ISHA_END_HADITH_EN = "'Abd Allah b. 'Amr reported the Prophet (ﷺ) as saying: The time of the Zuhr prayer is as along as the time of the 'Asr prayer has not come; the time of the Asr prayer is as long as the sun has not become yellow; the time of the Maghrib prayer is as long as the twilight has not ended; the time of the Isha prayer is up to midnight; and the time of the Fajr prayer is as long as the sun has not risen."
private let PHONE_DUHA_HADITH_ONE_AR = "حَدَّثَنَا أَبُو جَعْفَرٍ السِّمْنَانِيُّ، حَدَّثَنَا أَبُو مُسْهِرٍ، حَدَّثَنَا إِسْمَاعِيلُ بْنُ عَيَّاشٍ، عَنْ بَحِيرِ بْنِ سَعْدٍ، عَنْ خَالِدِ بْنِ مَعْدَانَ، عَنْ جُبَيْرِ بْنِ نُفَيْرٍ، عَنْ أَبِي الدَّرْدَاءِ، وَأَبِي، ذَرٍّ عَنْ رَسُولِ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ ‏ \"‏ عَنِ اللَّهِ، عَزَّ وَجَلَّ أَنَّهُ قَالَ ابْنَ آدَمَ ارْكَعْ لِي مِنْ أَوَّلِ النَّهَارِ أَرْبَعَ رَكَعَاتٍ أَكْفِكَ آخِرَهُ ‏\"‏."
private let PHONE_DUHA_HADITH_ONE_EN = "Allah's Messenger narrated that Allah, Blessed and Most High said: \"Son of Adam: Perform four Rak'ah for Me in the beginning of the day it will suffice you for the latter part of it\"."
private let PHONE_DUHA_HADITH_TWO_AR = "حَدَّثَنَا عَبْدُ اللَّهِ بْنُ مُحَمَّدِ بْنِ أَسْمَاءَ الضُّبَعِيُّ، حَدَّثَنَا مَهْدِيٌّ، - وَهُوَ ابْنُ مَيْمُونٍ - حَدَّثَنَا وَاصِلٌ، مَوْلَى أَبِي عُيَيْنَةَ عَنْ يَحْيَى بْنِ عُقَيْلٍ، عَنْ يَحْيَى بْنِ يَعْمَرَ، عَنْ أَبِي الأَسْوَدِ الدُّؤَلِيِّ، عَنْ أَبِي ذَرٍّ، عَنِ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ أَنَّهُ قَالَ ‏ \"‏ يُصْبِحُ عَلَى كُلِّ سُلاَمَى مِنْ أَحَدِكُمْ صَدَقَةٌ فَكُلُّ تَسْبِيحَةٍ صَدَقَةٌ وَكُلُّ تَحْمِيدَةٍ صَدَقَةٌ وَكُلُّ تَهْلِيلَةٍ صَدَقَةٌ وَكُلُّ تَكْبِيرَةٍ صَدَقَةٌ وَأَمْرٌ بِالْمَعْرُوفِ صَدَقَةٌ وَنَهْىٌ عَنِ الْمُنْكَرِ صَدَقَةٌ وَيُجْزِئُ مِنْ ذَلِكَ رَكْعَتَانِ يَرْكَعُهُمَا مِنَ الضُّحَى‏\"."
private let PHONE_DUHA_HADITH_TWO_EN = "Abu Dharr reported Allah's Apostle (ﷺ) as saying: \"In the morning charity is due from every bone in the body of every one of you. Every utterance of Allah's glorification is an act of charity. Every utterance of praise of Him is an act of charity, every utterance of profession of His Oneness is an act of charity, every utterance of profession of His Greatness is an act of charity, enjoining good is an act of charity, forbidding what is distreputable is an act of charity, and two rak'ahs which one prays in the forenoon will suffice\"."
private let PHONE_DUHA_HADITH_THREE_AR = "قَالَ رَسُولُ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ ‏\"‏صَلِّ صَلاَةَ الصُّبْحِ ثُمَّ أَقْصِرْ عَنِ الصَّلاَةِ حَتَّى تَطْلُعَ الشَّمْسُ حَتَّى تَرْتَفِعَ فَإِنَّهَا تَطْلُعُ حِينَ تَطْلُعُ بَيْنَ قَرْنَىْ شَيْطَانٍ وَحِينَئِذٍ يَسْجُدُ لَهَا الْكُفَّارُ ثُمَّ صَلِّ فَإِنَّ الصَّلاَةَ مَشْهُودَةٌ مَحْضُورَةٌ حَتَّى يَسْتَقِلَّ الظِّلُّ بِالرُّمْحِ ثُمَّ أَقْصِرْ عَنِ الصَّلاَةِ فَإِنَّ حِينَئِذٍ تُسْجَرُ جَهَنَّمُ ‏\"‏."
private let PHONE_DUHA_HADITH_THREE_EN = "Messenger of Allah (ﷺ) said: “Observe the dawn prayer, then stop praying when the sun is rising till it is fully up, for when it rises it comes up between the horns of Satan, and the unbelievers prostrate themselves to it at that time. Then pray, for the prayer is witnessed and attended (by angels) till the shadow becomes about the length of a lance; then cease prayer, for at that time Hell is heated up.”"
private let PHONE_LAST_THIRD_HADITH_AR = "أَنَّ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ ‏ \"يَنْزِلُ رَبُّنَا تَبَارَكَ وَتَعَالَى كُلَّ لَيْلَةٍ إِلَى السَّمَاءِ الدُّنْيَا حِينَ يَبْقَى ثُلُثُ اللَّيْلِ الْآخِرِ فَيَقُولُ مَنْ يَدْعُونِي فَأَسْتَجِيبَ لَهُ وَمَنْ يَسْأَلُنِي فَأُعْطِيَهُ وَمَنْ يَسْتَغْفِرُنِي فَأَغْفِرَ لَهُ ‏\"‏.‏"
private let PHONE_LAST_THIRD_HADITH_EN = "Allah's Messenger (ﷺ) said, \"Our Lord, the Blessed and the Exalted, descends every night to the lowest heaven when one-third of the latter part of the night is left, and says: Who supplicates Me so that I may answer him? Who asks Me so that I may give to him? Who asks Me forgiveness so that I may forgive him?\""
private let PHONE_AYYAM_HADITH_ONE_AR = "حَدَّثَنَا مُحَمَّدُ بْنُ كَثِيرٍ، حَدَّثَنَا هَمَّامٌ، عَنْ أَنَسٍ، أَخِي مُحَمَّدٍ عَنِ ابْنِ مِلْحَانَ الْقَيْسِيِّ، عَنْ أَبِيهِ، قَالَ كَانَ رَسُولُ اللَّهِ صلى الله عليه وسلم يَأْمُرُنَا أَنْ نَصُومَ الْبِيضَ ثَلاَثَ عَشْرَةَ وَأَرْبَعَ عَشْرَةَ وَخَمْسَ عَشْرَةَ. قَالَ وَقَالَ: هُنَّ كَهَيْئَةِ الدَّهْرِ."
private let PHONE_AYYAM_HADITH_ONE_EN = "Narrated Qatadah Ibn Malhan al-Qaysi: The Messenger of Allah (ﷺ) used to command us to fast the days of the white (nights): thirteenth, fourteenth and fifteenth of the month. He said: This is like keeping perpetual fast."
private let PHONE_AYYAM_HADITH_TWO_AR = "حَدَّثَنَا مَحْمُودُ بْنُ غَيْلاَنَ، حَدَّثَنَا أَبُو دَاوُدَ، قَالَ أَنْبَأَنَا شُعْبَةُ، عَنِ الأَعْمَشِ، قَالَ سَمِعْتُ يَحْيَى بْنَ سَامٍ، يُحَدِّثُ عَنْ مُوسَى بْنِ طَلْحَةَ، قَالَ سَمِعْتُ أَبَا ذَرٍّ، يَقُولُ قَالَ رَسُولُ اللَّهِ صلى الله عليه وسلم: يَا أَبَا ذَرٍّ إِذَا صُمْتَ مِنَ الشَّهْرِ ثَلاَثَةَ أَيَّامٍ فَصُمْ ثَلاَثَ عَشْرَةَ وَأَرْبَعَ عَشْرَةَ وَخَمْسَ عَشْرَةَ."
private let PHONE_AYYAM_HADITH_TWO_EN = "Abu Dharr narrated that the Messenger of Allah said: \"O Abu Dharr! When you fast three days out of a month, then fast the thirteenth, fourteenth, and fifteenth.\""
private let PHONE_AYYAM_HADITH_THREE_AR = "أَخْبَرَنَا الْقَاسِمُ بْنُ زَكَرِيَّا، قَالَ حَدَّثَنَا عُبَيْدُ اللَّهِ، قَالَ حَدَّثَنَا يَعْقُوبُ، عَنْ جَعْفَرٍ، عَنْ سَعِيدٍ، عَنِ ابْنِ عَبَّاسٍ، قَالَ كَانَ رَسُولُ اللَّهِ صلى الله عليه وسلم لاَ يُفْطِرُ أَيَّامَ الْبِيضِ فِي حَضَرٍ وَلاَ سَفَرٍ."
private let PHONE_AYYAM_HADITH_THREE_EN = "It was narrated that Ibn 'Abbas said: \"The Messenger of Allah would not break fast on the days of Al-Bid whether he was a resident or traveling.\""
private let PHONE_JUMUAH_AYAH_AR = "قَالَ اللَّهُ تَعَالَى: يَـٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوٓا۟ إِذَا نُودِىَ لِلصَّلَوٰةِ مِن يَوْمِ ٱلْجُمُعَةِ فَٱسْعَوْا۟ إِلَىٰ ذِكْرِ ٱللَّهِ وَذَرُوا۟ ٱلْبَيْعَ ۚ ذَٰلِكُمْ خَيْرٌۭ لَّكُمْ إِن كُنتُمْ تَعْلَمُونَ"
private let PHONE_JUMUAH_AYAH_EN = "Allah, the Exalted, said: \"O believers! When the call to prayer is made on Friday, then proceed (diligently) to the remembrance of Allah and leave off (your) business. That is best for you, if only you knew\" [62:9]"
private let PHONE_JUMUAH_HADITH_ONE_AR = "عَنِ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ ‏ \"الْجُمُعَةُ حَقٌّ وَاجِبٌ عَلَى كُلِّ مُسْلِمٍ فِي جَمَاعَةٍ إِلاَّ أَرْبَعَةً عَبْدٌ مَمْلُوكٌ أَوِ امْرَأَةٌ أَوْ صَبِيٌّ أَوْ مَرِيضٌ‏\""
private let PHONE_JUMUAH_HADITH_ONE_EN = "The Prophet (ﷺ) said: \"The Friday prayer in congregation is a necessary duty for every Muslim, with four exceptions; a slave, a woman, a boy, and a sick person.\""
private let PHONE_JUMUAH_HADITH_TWO_AR = "عَنِ النَّبِيِّ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ قَالَ ‏ \"مَنِ اغْتَسَلَ ثُمَّ أَتَى الْجُمُعَةَ فَصَلَّى مَا قُدِّرَ لَهُ ثُمَّ أَنْصَتَ حَتَّى يَفْرُغَ مِنْ خُطْبَتِهِ ثُمَّ يُصَلِّيَ مَعَهُ غُفِرَ لَهُ مَا بَيْنَهُ وَبَيْنَ الْجُمُعَةِ الأُخْرَى وَفَضْلَ ثَلاَثَةِ أَيَّامٍ‏\"‏‏"
private let PHONE_JUMUAH_HADITH_TWO_EN = "The Prophet (ﷺ) said: \"He who took a bath and then came for Jumu'ah prayer and then prayed what was fixed for him, then kept silence till the Imam finished the sermon, and then prayed along with him, his sins between that time and the next Friday would be forgiven, and even of three days more.\""
private let PHONE_JUMUAH_HADITH_THREE_AR = "حَدَّثَنَا عَبْدُ اللَّهِ بْنُ يُوسُفَ، قَالَ أَخْبَرَنَا مَالِكٌ، عَنْ نَافِعٍ، عَنْ عَبْدِ اللَّهِ بْنِ عُمَرَ، أَنَّ رَسُولَ اللَّهِ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ كَانَ يُصَلِّي قَبْلَ الظُّهْرِ رَكْعَتَيْنِ، وَبَعْدَهَا رَكْعَتَيْنِ، وَبَعْدَ الْمَغْرِبِ رَكْعَتَيْنِ فِي بَيْتِهِ، وَبَعْدَ الْعِشَاءِ رَكْعَتَيْنِ وَكَانَ لاَ يُصَلِّي بَعْدَ الْجُمُعَةِ حَتَّى يَنْصَرِفَ فَيُصَلِّي رَكْعَتَيْنِ‏.‏"
private let PHONE_JUMUAH_HADITH_THREE_EN = "Narrated `Abdullah bin `Umar: Allah's Messenger (ﷺ) used to pray two rak`at before the Zuhr prayer and two rak`at after it. He also used to pray two rak`at after the Maghrib prayer in his house, and two rak`at after the `Isha' prayer. He never prayed after Jumu'ah prayer till he departed (from the Mosque), and then he would pray two rak`at at home."

private func phoneSelectionHaptic() {
    let generator = UISelectionFeedbackGenerator()
    generator.prepare()
    generator.selectionChanged()
}

private func phoneGlowPulsePhase(_ date: Date) -> (base: Double, phase: Double) {
    let seconds = date.timeIntervalSince1970.truncatingRemainder(dividingBy: PHONE_TEXT_GLOW_PULSE_DURATION)
    let normalized = seconds / PHONE_TEXT_GLOW_PULSE_DURATION
    let phase = (sin(normalized * 2 * .pi) + 1) / 2
    let base = 0.35 * (1 - phase)
    return (base, phase)
}

private func phoneSentenceCaseMonth(_ value: String) -> String {
    let lower = value.lowercased()
    guard let first = lower.first else { return value }
    return String(first).uppercased() + String(lower.dropFirst())
}

private func phoneDisplayFont(size: CGFloat, weight: Font.Weight = .medium) -> Font {
    .system(size: size, weight: weight, design: .default)
}

private func phoneTextFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
    .system(size: size, weight: weight, design: .default)
}

/// Same Amiri face as the production site, for every UI language.
/// A Turkish locale otherwise substitutes a different system Arabic font.
private enum BundledArabicFont {
    static let postScriptName: String = {
        if let url = Bundle.main.url(forResource: "Amiri-Regular", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        return "Amiri-Regular"
    }()
}

private func phoneArabicUIFont(size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
    if let font = UIFont(name: BundledArabicFont.postScriptName, size: size) {
        return font
    }
    return UIFont.systemFont(ofSize: size, weight: weight)
}

func phoneLabelTracking(_ amount: CGFloat) -> CGFloat {
    if AppLanguage.isRightToLeft || AppLanguage.code == "bn" { return 0 }
    return amount
}

func phoneArabicFont(size: CGFloat, weight: UIFont.Weight = .regular) -> Font {
    Font(phoneArabicUIFont(size: size, weight: weight))
}

/// Amiri's body sits smaller than Latin and Cyrillic at the same point size.
let phoneArabicScriptScale: CGFloat = 1.32

/// Hole copy only. The em box is mostly empty, so the ring text needs a larger step than the rest of the UI.
let phoneHoleArabicScriptScale: CGFloat = 1.62

private func phonePhaseTitleFont(containerSize: CGSize) -> Font {
    phoneDisplayFont(size: min(44, containerSize.width * 0.112), weight: .semibold)
}

private func phoneHijriDateFont(containerSize: CGSize) -> Font {
    phoneDisplayFont(size: min(26, containerSize.width * 0.069), weight: .medium)
}

private func phoneSectionTitleFont(containerSize: CGSize) -> Font {
    phoneDisplayFont(size: min(24, containerSize.width * 0.064), weight: .semibold)
}

private func phoneBodyFont(containerSize: CGSize) -> Font {
    phoneTextFont(size: min(19, containerSize.width * 0.051), weight: .regular)
}

private func phoneLabelFont(containerSize: CGSize) -> Font {
    phoneTextFont(size: min(18, containerSize.width * 0.048), weight: .semibold)
}

private func phoneTranslationFont(containerSize: CGSize) -> Font {
    phoneTextFont(size: min(20, containerSize.width * 0.054), weight: .regular)
}

private func phoneMetadataFont(containerSize: CGSize) -> Font {
    phoneTextFont(size: min(17, containerSize.width * 0.046), weight: .medium)
}

private enum PhoneSurfaceTone {
    case standard
    case reading

    var fillTop: Color {
        switch self {
        case .standard:
            return Color(red: 0.138, green: 0.108, blue: 0.087).opacity(0.94)
        case .reading:
            return Color(red: 0.126, green: 0.098, blue: 0.079).opacity(0.97)
        }
    }

    var fillBottom: Color {
        switch self {
        case .standard:
            return Color(red: 0.088, green: 0.071, blue: 0.058).opacity(0.97)
        case .reading:
            return Color(red: 0.068, green: 0.055, blue: 0.046).opacity(0.985)
        }
    }

    var edgeOpacity: Double {
        switch self {
        case .standard:
            return 0.045
        case .reading:
            return 0.035
        }
    }
}

private struct PhoneDebossedTextModifier: ViewModifier {
    let highlightOpacity: Double
    let shadowOpacity: Double
    let ambientOpacity: Double

    func body(content: Content) -> some View {
        content
            .shadow(color: Color.white.opacity(highlightOpacity), radius: 0, x: 0, y: -0.55)
            .shadow(color: PHONE_DRY_SHADE.opacity(shadowOpacity), radius: 0, x: 0, y: 0.85)
            .shadow(color: Color.black.opacity(ambientOpacity), radius: 2.4, x: 0, y: 1.45)
    }
}

private extension View {
    func phoneDebossedTitle() -> some View {
        modifier(PhoneDebossedTextModifier(
            highlightOpacity: 0.1,
            shadowOpacity: 0.22,
            ambientOpacity: 0.1
        ))
    }

    func phoneDebossedBody() -> some View {
        modifier(PhoneDebossedTextModifier(
            highlightOpacity: 0.06,
            shadowOpacity: 0.16,
            ambientOpacity: 0.07
        ))
    }
}

private enum PhoneReadingScreenMode {
    case dalil
    case technical
}

private enum PhoneSecondaryScreen: Equatable {
    case hijri
    case dalil(String)
    case technical(String)
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var notificationOverlay: PhoneNotificationOverlayStore
    @AppStorage("phone.lastLoadingStillKey") private var persistedLoadingStillKeyRaw = PhonePhaseBackgroundKey.fajr.rawValue // legacy; home UI is image-free
    @State private var automaticLocation: Location = .mecca
    @State private var snapshot: ComputedIslamicDay?
    @State private var now = Date()
    
    // Debug Time Travel (shake to reveal). Release builds leave the offset at zero.
    #if DEBUG
    @State private var showTimeTravel = false
    @State private var monthOffset = 0
    @State private var dayOffset = 0
    @State private var hourOffset: Double = 0
    #endif
    @State private var timeOffsetMs: Int64 = ContentView.debugRenderOffsetMs()
    @State private var secondaryScreen: PhoneSecondaryScreen?
    @State private var isInteractionLocked = false
    @State private var interactionLockTask: Task<Void, Never>?
    @State private var showsStartupLoadingStill = true
    @State private var startupDialOpacity = 0.0

    private var effectiveNow: Date {
        if timeOffsetMs == 0 { return now }
        return now.addingTimeInterval(Double(timeOffsetMs) / 1000)
    }

    /// Debug screenshots. Release builds ignore it. Example: `-IDDRenderNow 2026-06-16T09:00:00Z`
    private static func debugRenderOffsetMs() -> Int64 {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        guard let flag = args.firstIndex(of: "-IDDRenderNow"), flag + 1 < args.count else { return 0 }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        guard let target = formatter.date(from: args[flag + 1]) else { return 0 }
        return Int64(target.timeIntervalSince(Date()) * 1000)
        #else
        return 0
        #endif
    }

    private var isScreenshotLaunch: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-IDDRenderNow")
        #else
        false
        #endif
    }

    #if DEBUG
    private var debugPushHandler: (() -> Void)? {
        sendNextDebugNotification
    }
    #endif
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fills the window under safe areas; avoids white gaps when GeometryReader’s
                // proposed size is shorter than the physical screen (seen on some simulators / tall devices).
                Color.black
                    .ignoresSafeArea(edges: .all)

                Image("PhoneHomeNightSkyBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                    .clipped()
                    .ignoresSafeArea(edges: .all)

                GeometryReader { geo in
                    homeSummarySection(containerSize: geo.size)
                        .opacity(secondaryScreen == nil ? 1 : 0.08)
                        .animation(
                            .easeInOut(duration: PHONE_PRIMARY_TRANSITION_DURATION),
                            value: secondaryScreen != nil
                        )
                        .allowsHitTesting(
                            !showsStartupLoadingStill &&
                            !isInteractionLocked &&
                            secondaryScreen == nil
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.horizontal, PHONE_HOME_EDGE_INSET)
                        .overlay {
                            #if DEBUG
                            ShakeDetectorView { showTimeTravel = true }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .allowsHitTesting(false)
                            #endif
                        }
                        .overlay {
                            if secondaryScreen != nil {
                                ZStack {
                                    Color(red: 0.07, green: 0.055, blue: 0.042)
                                        .opacity(0.46)

                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.11, green: 0.085, blue: 0.062).opacity(0.34),
                                            Color.black.opacity(0.22),
                                            Color(red: 0.045, green: 0.036, blue: 0.028).opacity(0.44)
                                        ],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )

                                    RadialGradient(
                                        colors: [
                                            Color(red: 0.23, green: 0.18, blue: 0.13).opacity(0.05),
                                            Color.clear
                                        ],
                                        center: .top,
                                        startRadius: 0,
                                        endRadius: min(geo.size.width * 0.7, 320)
                                    )

                                    PHONE_DUST_TINT
                                        .opacity(0.12)
                                        .blendMode(.multiply)
                                }
                                .ignoresSafeArea()
                                .allowsHitTesting(!isInteractionLocked)
                                .onTapGesture {
                                    dismissSecondaryScreen(triggerHaptic: false)
                                }
                            }
                        }
                        .overlay {
                            if let snapshot, let secondaryScreen {
                                PhoneSecondaryScreenContainer(
                                    screen: secondaryScreen,
                                    snapshot: snapshot,
                                    containerSize: geo.size,
                                    onShowDalil: presentDalilScreen,
                                    onShowTechnical: presentTechnicalScreen,
                                    onDismiss: { dismissSecondaryScreen(triggerHaptic: false) }
                                )
                                .allowsHitTesting(!isInteractionLocked)
                                .transition(
                                    .asymmetric(
                                        insertion: .offset(y: PHONE_SECONDARY_SCREEN_OFFSET).combined(with: .opacity),
                                        removal: .opacity
                                    )
                                )
                            }
                        }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .toolbarBackground(.hidden, for: .navigationBar)
        .task {
            await refreshSnapshot(forceResolveLocation: true)
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                now = Date()
            }
        }
        .task {
            while !Task.isCancelled {
                await refreshSnapshot(forceResolveLocation: false)
                let currentSnapshot = snapshot
                let currentNow = effectiveNow
                try? await Task.sleep(for: .seconds(secondsUntilNextRefresh(from: currentNow, snapshot: currentSnapshot)))
            }
        }
        .onChange(of: timeOffsetMs) { _ in recalcSnapshot() }
        .onChange(of: snapshot != nil) { hasSnapshot in
            guard hasSnapshot, showsStartupLoadingStill else { return }
            Task {
                try? await Task.sleep(for: .milliseconds(120))
                await MainActor.run {
                    withAnimation(.easeInOut(duration: PHONE_PRIMARY_TRANSITION_DURATION)) {
                        startupDialOpacity = 1
                    }
                }
                try? await Task.sleep(for: .seconds(PHONE_PRIMARY_TRANSITION_DURATION))
                await MainActor.run {
                    showsStartupLoadingStill = false
                    if notificationOverlay.currentMessage != nil {
                        notificationOverlay.resumePresentationIfNeeded()
                    }
                }
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                Task { await refreshSnapshot(forceResolveLocation: true) }
            }
        }
        #if DEBUG
        .sheet(isPresented: $showTimeTravel) {
            TimeTravelSheet(
                monthOffset: $monthOffset,
                dayOffset: $dayOffset,
                hourOffset: $hourOffset,
                timeOffsetMs: $timeOffsetMs,
                currentHijriDay: snapshot?.hijriDate.day ?? 1,
                onDebugPush: debugPushHandler
            )
        }
        #endif
        .onDisappear {
            interactionLockTask?.cancel()
        }
        .onAppear {
            startupDialOpacity = showsStartupLoadingStill ? 0 : 1
            if notificationOverlay.currentMessage != nil {
                if showsStartupLoadingStill {
                    notificationOverlay.suspendPresentation()
                }
                returnToMainScreenForNotification()
            }
        }
        .onChange(of: notificationOverlay.presentationID) { _ in
            guard notificationOverlay.currentMessage != nil else { return }
            if showsStartupLoadingStill {
                notificationOverlay.suspendPresentation()
            }
            returnToMainScreenForNotification()
        }
    }
    
    private func recalcSnapshot() {
        let updatedSnapshot = computeIslamicDaySnapshot(now: effectiveNow, location: automaticLocation)
        snapshot = updatedSnapshot
        if let updatedSnapshot {
            updateLoadingStillKey(with: updatedSnapshot, renderNow: effectiveNow)
            WatchMirrorSyncService.shared.push(
                snapshot: updatedSnapshot,
                location: automaticLocation,
                renderNow: effectiveNow
            )
        }
    }

    private func secondsUntilNextRefresh(from date: Date, snapshot: ComputedIslamicDay?) -> Double {
        let calendar = Calendar.current
        let nextMinute = calendar.nextDate(
            after: date,
            matching: DateComponents(second: 0),
            matchingPolicy: .nextTime
        ) ?? date.addingTimeInterval(60)
        let nextTransition = snapshot.map { getNextTransition(now: date, timeline: $0.timeline).at } ?? nextMinute
        let refreshAt = min(nextMinute, nextTransition)
        return max(1, refreshAt.timeIntervalSince(date) + 0.25)
    }
    
    private func homeSummarySection(containerSize: CGSize) -> some View {
        Group {
            if let snapshot {
                let homePresentation = makePhoneHomePresentation(snapshot: snapshot, now: effectiveNow)
                let contentWidth = max(0, containerSize.width - PHONE_HOME_EDGE_INSET * 2)
                let dialSize = phoneHomeDialOuterDiameter(contentWidth: contentWidth)
                let h = containerSize.height
                let ringOuterTop = h * 0.5 - dialSize * 0.5 - PHONE_HOME_DIAL_UP_SHIFT

                ZStack(alignment: .top) {
                    PhonePreStillsDialView(
                        snapshot: snapshot,
                        now: effectiveNow,
                        observerLocation: automaticLocation,
                        presentation: homePresentation,
                        interactionsEnabled: !isInteractionLocked,
                        onDateTap: beginInsightPresentation,
                        onCurrentSectorTap: beginCurrentSectorReading,
                        onWhiteDaysTap: beginAyyamReading
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // Jibril taught the prayer times, above the ring (matches web header).
                    VStack(spacing: 0) {
                        PhoneDialBelowRingAyah(layoutWidth: containerSize.width)
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, 8)
                    .allowsHitTesting(false)

                    // Below ring: ornament divider → OBSERVE + cue (matches web `DialPostRingGuidance`).
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: ringOuterTop + dialSize + 12)
                        PhaseGuidanceDivider(
                            lineColor: PhaseGuidancePalette.sandPrimary.opacity(0.28),
                            layoutWidth: containerSize.width
                        )
                        Spacer()
                            .frame(height: 12)
                        PhaseGuidanceHeader(
                            modeLabel: phonePhaseGuidanceModeLabel(
                                displayTitle: homePresentation.displayTitle,
                                cueText: homePresentation.currentCueText
                            ),
                            guidanceText: homePresentation.currentCueText,
                            layoutWidth: containerSize.width,
                            layoutHeight: containerSize.height
                        )
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .allowsHitTesting(false)
                }
                .opacity(startupDialOpacity)
            } else {
                Color.clear
            }
        }
    }

    private func beginInsightPresentation() {
        guard
            !isInteractionLocked,
            secondaryScreen == nil
        else { return }
        lockInteractions()
        notificationOverlay.dismissIfVisible()
        phoneSelectionHaptic()
        withAnimation(.easeInOut(duration: PHONE_PRIMARY_TRANSITION_DURATION)) {
            secondaryScreen = .hijri
        }
    }

    private func dismissInsightPresentation(triggerHaptic: Bool) {
        guard case .hijri? = secondaryScreen else { return }
        dismissSecondaryScreen(triggerHaptic: triggerHaptic)
    }

    private func beginAyyamReading() {
        guard !isInteractionLocked, secondaryScreen == nil else { return }
        presentDalilScreen("Ayyam al-Bid")
    }

    private func beginCurrentSectorReading() {
        guard
            let snapshot,
            let title = phoneReadingTitle(
                for: makePhoneHomePresentation(snapshot: snapshot, now: effectiveNow)
            )
        else { return }

        beginSectorSpotlight(title: title)
    }

    private func beginSectorSpotlight(title: String) {
        guard
            !isInteractionLocked,
            secondaryScreen == nil
        else { return }
        presentDalilScreen(title)
    }

    private func presentDalilScreen(_ title: String) {
        lockInteractions()
        notificationOverlay.dismissIfVisible()
        phoneSelectionHaptic()
        withAnimation(.easeInOut(duration: PHONE_PRIMARY_TRANSITION_DURATION)) {
            secondaryScreen = .dalil(title)
        }
    }

    private func presentTechnicalScreen(_ title: String) {
        guard !isInteractionLocked else { return }
        lockInteractions()
        withAnimation(.easeInOut(duration: PHONE_PRIMARY_TRANSITION_DURATION)) {
            secondaryScreen = .technical(title)
        }
    }

    private func dismissSecondaryScreen(triggerHaptic: Bool = true) {
        guard secondaryScreen != nil else { return }
        lockInteractions()
        if triggerHaptic {
            phoneSelectionHaptic()
        }
        withAnimation(.easeInOut(duration: PHONE_PRIMARY_TRANSITION_DURATION)) {
            secondaryScreen = nil
        }
    }

    private func lockInteractions() {
        interactionLockTask?.cancel()
        isInteractionLocked = true
        interactionLockTask = Task {
            try? await Task.sleep(for: .seconds(PHONE_PRIMARY_TRANSITION_DURATION))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                isInteractionLocked = false
            }
        }
    }

    private func returnToMainScreenForNotification() {
        interactionLockTask?.cancel()
        #if DEBUG
        showTimeTravel = false
        #endif
        let needsAnimatedReturn = secondaryScreen != nil

        guard needsAnimatedReturn else {
            isInteractionLocked = false
            secondaryScreen = nil
            return
        }

        isInteractionLocked = true
        withAnimation(.easeInOut(duration: PHONE_PRIMARY_TRANSITION_DURATION)) {
            secondaryScreen = nil
        }

        interactionLockTask = Task {
            try? await Task.sleep(for: .seconds(PHONE_PRIMARY_TRANSITION_DURATION))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                isInteractionLocked = false
            }
        }
    }
    
    private func refreshSnapshot(forceResolveLocation: Bool) async {
        if isScreenshotLaunch {
            automaticLocation = .mecca
        } else if forceResolveLocation || snapshot == nil {
            let result = await resolveGeoResult()
            automaticLocation = result.location
            if forceResolveLocation {
                Task {
                    await PrayerNotificationScheduler.requestAndSchedule(location: automaticLocation)
                }
            }
        }
        
        let currentNow = Date()
        now = currentNow
        let displayNow = currentNow.addingTimeInterval(Double(timeOffsetMs) / 1000)
        let updatedSnapshot = computeIslamicDaySnapshot(now: displayNow, location: automaticLocation)
        snapshot = updatedSnapshot
        if let updatedSnapshot {
            updateLoadingStillKey(with: updatedSnapshot, renderNow: displayNow)
            WatchMirrorSyncService.shared.push(
                snapshot: updatedSnapshot,
                location: automaticLocation,
                renderNow: displayNow,
                generatedAt: currentNow
            )
        }
    }

    private func updateLoadingStillKey(with snapshot: ComputedIslamicDay, renderNow: Date) {
        let nextKey = makePhoneHomePresentation(snapshot: snapshot, now: renderNow).backgroundKey
        persistedLoadingStillKeyRaw = nextKey.rawValue
    }

    #if DEBUG
    private func sendNextDebugNotification() {
        Task {
            await PrayerNotificationScheduler.sendSequentialDebugNotification(
                date: effectiveNow,
                location: automaticLocation,
                surface: "ios"
            )
        }
    }
    #endif
}

private struct PhonePanelBackground: View {
    let cornerRadius: CGFloat
    let tone: PhoneSurfaceTone

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        tone.fillTop,
                        tone.fillBottom
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                PHONE_PANEL_HIGHLIGHT,
                                Color(red: 0.22, green: 0.17, blue: 0.13).opacity(0.05),
                                Color.black.opacity(0.03)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.18, green: 0.14, blue: 0.11).opacity(0.08),
                                Color.clear,
                                Color(red: 0.04, green: 0.03, blue: 0.024).opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .blendMode(.multiply)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        PHONE_PANEL_STROKE.opacity(tone.edgeOpacity / 0.045),
                        lineWidth: 0.7
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                PHONE_PANEL_HIGHLIGHT,
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.45
                    )
                    .padding(0.75)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.34, green: 0.27, blue: 0.21).opacity(0.03),
                                Color.clear
                            ],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: 260
                        )
                    )
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(red: 0.03, green: 0.025, blue: 0.02).opacity(0.16))
                    .blur(radius: 24)
                    .offset(y: 3)
            )
            .shadow(color: PHONE_PANEL_SHADOW, radius: 24, x: 0, y: 4)
    }
}

private struct PhonePanel<Content: View>: View {
    let cornerRadius: CGFloat
    let tone: PhoneSurfaceTone
    private let content: Content

    init(
        cornerRadius: CGFloat = PHONE_PANEL_RADIUS,
        tone: PhoneSurfaceTone = .standard,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.tone = tone
        self.content = content()
    }

    var body: some View {
        content
            .padding(.horizontal, PHONE_PANEL_HORIZONTAL_PADDING)
            .padding(.vertical, PHONE_PANEL_VERTICAL_PADDING)
            .background(PhonePanelBackground(cornerRadius: cornerRadius, tone: tone))
    }
}

private struct HijriEngravedLabelsModifier: ViewModifier {
    let isEid: Bool

    func body(content: Content) -> some View {
        let hi = isEid ? Color.white.opacity(0.32) : Color.white.opacity(0.24)
        let lo = isEid ? Color.black.opacity(0.42) : Color.black.opacity(0.52)
        content
            .shadow(color: hi, radius: 0, x: 0, y: -0.5)
            .shadow(color: lo, radius: 0, x: 0, y: 0.9)
            .shadow(color: lo.opacity(0.38), radius: 1.2, x: 0, y: 1.3)
    }
}

private struct PhoneHijriDimensionalGoldModifier: ViewModifier {
    let isEid: Bool
    let secondary: Bool

    func body(content: Content) -> some View {
        if isEid {
            content
                .foregroundStyle(Color(red: 0.06, green: 0.73, blue: 0.51))
                .modifier(HijriEngravedLabelsModifier(isEid: true))
        } else {
            let top = secondary
                ? Color(red: 0.9, green: 0.8, blue: 0.55)
                : Color(red: 0.95, green: 0.84, blue: 0.58)
            let mid = secondary
                ? Color(red: 0.77, green: 0.61, blue: 0.24)
                : Color(red: 0.83, green: 0.66, blue: 0.24)
            let bottom = secondary
                ? Color(red: 0.49, green: 0.36, blue: 0.12)
                : Color(red: 0.57, green: 0.41, blue: 0.1)
            let topLight = Color.white.opacity(0.12)
            let warmLift = Color(red: 1, green: 0.95, blue: 0.78).opacity(0.06)
            let innerGlow = (secondary ? Colors.secondaryGold : Colors.primaryGold).opacity(0.07)
            let shade = Color.black.opacity(0.42)

            content
                .foregroundStyle(
                    LinearGradient(
                        colors: [top, mid, bottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: topLight, radius: 0, x: 0, y: -0.7)
                .shadow(color: warmLift, radius: 1.0, x: 0, y: -0.2)
                .shadow(color: innerGlow, radius: 2.8)
                .shadow(color: shade, radius: 0, x: 0, y: 1.0)
                .shadow(color: shade.opacity(0.5), radius: 1.6, x: 0, y: 1.4)
        }
    }
}

private struct HijriDateLabels: View {
    private let hijriDate: HijriDate
    private let parts: (dayMonth: String, year: String, isEid: Bool)
    private let showYear: Bool
    private let useCompactDayMonth: Bool
    private let infoProgress: Double
    private let isInteractive: Bool
    private let onTap: (() -> Void)?

    init(
        hijriDate: HijriDate,
        showYear: Bool = true,
        infoProgress: Double = 0,
        isInteractive: Bool = false,
        onTap: (() -> Void)? = nil
    ) {
        self.hijriDate = hijriDate
        self.parts = formatHijriDateParts(hijriDate)
        self.showYear = showYear
        self.useCompactDayMonth = L10n.monthNeedsCompact(monthNumber: hijriDate.monthNumber)
        self.infoProgress = max(0, min(1, infoProgress))
        self.isInteractive = isInteractive
        self.onTap = onTap
    }

    private var firstLineUppercased: String {
        if parts.isEid {
            let eid = L10n.eidHoleTitle(monthNumber: hijriDate.monthNumber, day: hijriDate.day)
            if !eid.isEmpty { return eid }
        }
        return L10n.holeDateLine(day: hijriDate.day, monthNumber: hijriDate.monthNumber)
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let phase = 0.25 + phoneGlowPulsePhase(timeline.date).phase * 0.75
            let glowStrength = CGFloat(infoProgress)
            let phaseValue = CGFloat(phase)
            let scale = 1 + glowStrength * (PHONE_DATE_INFO_SCALE - 1)
            let goldOpacity = (0.14 + phase * 0.32) * Double(glowStrength)
            let whiteOpacity = (0.05 + phase * 0.14) * Double(glowStrength)
            let goldRadius = CGFloat(7) + glowStrength * CGFloat(4) + phaseValue * CGFloat(10)
            let whiteRadius = CGFloat(3) + glowStrength * CGFloat(2) + phaseValue * CGFloat(6)

            VStack(spacing: 2) {
                Text(firstLineUppercased)
                    .font(
                        AppLanguage.isRightToLeft
                            ? phoneArabicFont(size: (useCompactDayMonth ? 15 : 18) * phoneHoleArabicScriptScale, weight: .semibold)
                            : .system(size: useCompactDayMonth ? 15 : 18, weight: .semibold)
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .modifier(PhoneHijriDimensionalGoldModifier(isEid: parts.isEid, secondary: false))
                if showYear {
                    Text(parts.year)
                        .font(
                            AppLanguage.isRightToLeft
                                ? phoneArabicFont(size: 17, weight: .semibold)
                                : .system(size: 14, weight: .semibold)
                        )
                        .modifier(PhoneHijriDimensionalGoldModifier(isEid: parts.isEid, secondary: true))
                }
            }
            .scaleEffect(scale)
            .brightness(-0.01 + phase * 0.04)
            .shadow(color: Colors.primaryGold.opacity(goldOpacity), radius: goldRadius)
            .shadow(color: Colors.secondaryGold.opacity(goldOpacity * 0.82), radius: goldRadius + CGFloat(5))
            .shadow(color: Color.white.opacity(whiteOpacity), radius: whiteRadius)
        }
        .contentShape(Rectangle())
        .allowsHitTesting(isInteractive)
        .onTapGesture {
            onTap?()
        }
    }
}

/// Shared wrapper so phone `RingView` options stay in the iOS target (pre–loading-stills layout, commit 83e97ab).
private struct PhoneRingView: View {
    let snapshot: ComputedIslamicDay
    let now: Date
    var observerLocation: Location? = nil
    var thicknessScale: CGFloat = 1
    var phoneInfoProgress: Double = 0

    var body: some View {
        RingView(
            snapshot: snapshot,
            now: now,
            thicknessScale: thicknessScale,
            renderVariant: .phone,
            phoneInfoProgress: phoneInfoProgress,
            observerLocation: observerLocation
        )
    }
}

/// Dial layout from pre–loading-stills era: fixed diameter from section + width (same as old tap math), inner labels in the ring hole.
private struct PhonePreStillsDialView: View {
    let snapshot: ComputedIslamicDay
    let now: Date
    var observerLocation: Location? = nil
    let presentation: PhoneHomePresentation
    let interactionsEnabled: Bool
    let onDateTap: () -> Void
    let onCurrentSectorTap: () -> Void
    let onWhiteDaysTap: () -> Void

    /// Sector line in the hole. On Eid, hide it during Duha and Dhuhr; Istiwa stays so the voluntary prayer is not read then.
    private var centerHoleSectorUpper: String? {
        if presentation.isEidDay {
            let raw = presentation.rawSectorTitle
            if raw == "Duha" || raw == "Dhuhr" || raw == "Jumu'ah" {
                return nil
            }
            return L10n.sectorRing(raw)
        }
        return L10n.sectorRing(presentation.displayTitle)
    }

    private var sectorTitleColor: Color {
        let name = presentation.isEidDay ? presentation.rawSectorTitle : presentation.displayTitle
        if name == "Jumu'ah" {
            return Color(red: 0.06, green: 0.73, blue: 0.51)
        }
        return Colors.coolLabel
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let dialSize = phoneHomeDialOuterDiameter(contentWidth: w)
            let dialCenter = CGPoint(x: w / 2, y: h / 2 - PHONE_HOME_DIAL_UP_SHIFT)
            let titleFontSize: CGFloat = 20
            /// Matches web `center-info-abs` width ratio (200px / 420px dial).
            let innerLabelWidth = min(dialSize * (200.0 / 420.0), 220)
            // Same nudge as web `.center-overlay` translate(-50%, calc(-50% - 10px)).
            let labelStackOffsetY = dialSize * (-10.0 / 420.0)
            // Hole geometry + label Y: same as Watch `WatchDialMetrics` / web `--sector-top` & `--date-top` in a 212px-tall inner box.
            let holeTop = dialSize * (0.5 - 0.25125)
            let holeHeight = dialSize * 0.5025
            let sectorY = holeTop + holeHeight * ((AppLanguage.isRightToLeft ? 46.0 : 55.0) / 212.0)
            let dateY = holeTop + holeHeight * (100.0 / 212.0)

            ZStack {
                PhoneRingView(snapshot: snapshot, now: now, observerLocation: observerLocation, phoneInfoProgress: 0)
                    .frame(width: dialSize, height: dialSize)

                ZStack(alignment: .top) {
                    Color.clear

                    if let sectorUpper = centerHoleSectorUpper {
                        Button {
                            onCurrentSectorTap()
                        } label: {
                            Text(sectorUpper)
                                .font(
                                    AppLanguage.isRightToLeft
                                        ? phoneArabicFont(
                                            size: (sectorUpper.count >= 15 ? titleFontSize * 0.78 : titleFontSize) * phoneHoleArabicScriptScale,
                                            weight: .regular
                                        )
                                        : .system(size: sectorUpper.count >= 15 ? titleFontSize * 0.78 : titleFontSize, weight: .light)
                                )
                                .tracking(phoneLabelTracking(titleFontSize * 0.1))
                                .foregroundColor(sectorTitleColor)
                                .multilineTextAlignment(.center)
                                .lineLimit(AppLanguage.isRightToLeft ? 1 : 2)
                                .minimumScaleFactor(AppLanguage.isRightToLeft ? 0.62 : 0.75)
                                .frame(maxWidth: innerLabelWidth)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(.plain)
                        .allowsHitTesting(interactionsEnabled)
                        .frame(maxWidth: .infinity)
                        .offset(y: sectorY)
                    } else if presentation.isEidDay {
                        Color.clear
                            .frame(maxWidth: innerLabelWidth)
                            .frame(height: titleFontSize + 18)
                            .allowsHitTesting(false)
                            .frame(maxWidth: .infinity)
                            .offset(y: sectorY)
                    }

                    HijriDateLabels(
                        hijriDate: snapshot.hijriDate,
                        infoProgress: 0,
                        isInteractive: interactionsEnabled,
                        onTap: onDateTap
                    )
                    .frame(maxWidth: innerLabelWidth)
                    .frame(maxWidth: .infinity)
                    .offset(y: dateY)

                    if isAyyamAlBid(snapshot.hijriDate) {
                        let compactMonth = L10n.monthNeedsCompact(monthNumber: snapshot.hijriDate.monthNumber)
                        let holeScale: CGFloat = AppLanguage.isRightToLeft ? phoneHoleArabicScriptScale : 1
                        let dateStackHeight = (compactMonth ? 15 : 18) * holeScale + 2 + (AppLanguage.isRightToLeft ? 17 : 14)
                        let sectorTextBottom = sectorY + 6 + titleFontSize * holeScale
                        let gap = dateY - sectorTextBottom
                        let ayyamY = dateY + dateStackHeight + gap - 14
                        Button {
                            onWhiteDaysTap()
                        } label: {
                            Text(L10n.sectorRing("Ayyam al-Bid"))
                                .font(
                                    AppLanguage.isRightToLeft
                                        ? phoneArabicFont(size: 16 * phoneHoleArabicScriptScale, weight: .regular)
                                        : .system(size: 16, weight: .thin)
                                )
                                .tracking(phoneLabelTracking(16 * 0.12))
                                .foregroundColor(Colors.coolLabel)
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                                .frame(maxWidth: innerLabelWidth)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(.plain)
                        .allowsHitTesting(interactionsEnabled)
                        .frame(maxWidth: .infinity)
                        .offset(y: ayyamY)
                    }
                }
                .frame(width: dialSize, height: dialSize)
                .offset(y: labelStackOffsetY)
            }
            .frame(width: dialSize, height: dialSize)
            .position(dialCenter)
            .frame(width: w, height: h)
        }
    }
}

/// The sentence above the ring: Jibril taught the prayer times (web `dial-below-ring-ayah`).
private struct PhoneDialBelowRingAyah: View {
    let layoutWidth: CGFloat

    private var contentWidth: CGFloat {
        min(layoutWidth - PHONE_HOME_EDGE_INSET * 2, min(layoutWidth - 40, 352))
    }

    private var textSize: CGFloat {
        AppLanguage.isRightToLeft
            ? min(layoutWidth * 0.042, 17)
            : min(layoutWidth * 0.039, 15.5)
    }

    var body: some View {
        Text(L10n.t("observeNote"))
            .font(
                AppLanguage.isRightToLeft
                    ? phoneArabicFont(size: textSize, weight: .regular)
                    : .system(size: textSize, weight: .regular, design: .serif)
            )
            .foregroundStyle(Colors.softQuoteWhite)
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .tracking(0)
            .environment(\.layoutDirection, AppLanguage.isRightToLeft ? .rightToLeft : .leftToRight)
            .frame(maxWidth: contentWidth)
            .padding(.bottom, 10)
    }
}

private enum PhoneOverlaySheetStyle {
    case panel
    case fullScreen
}

private struct PhoneOverlaySheet<Content: View>: View {
    let containerSize: CGSize
    let maxHeightRatio: CGFloat
    let isCentered: Bool
    let tone: PhoneSurfaceTone
    let style: PhoneOverlaySheetStyle
    /// When true, full-screen overlay uses solid black (Dalil reading) instead of manuscript gradients.
    let solidBlackBackdrop: Bool
    let onTapDismiss: (() -> Void)?
    private let content: Content

    init(
        containerSize: CGSize,
        maxHeightRatio: CGFloat,
        isCentered: Bool = false,
        tone: PhoneSurfaceTone = .standard,
        style: PhoneOverlaySheetStyle = .panel,
        solidBlackBackdrop: Bool = false,
        onTapDismiss: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.containerSize = containerSize
        self.maxHeightRatio = maxHeightRatio
        self.isCentered = isCentered
        self.tone = tone
        self.style = style
        self.solidBlackBackdrop = solidBlackBackdrop
        self.onTapDismiss = onTapDismiss
        self.content = content()
    }

    var body: some View {
        Group {
            switch style {
            case .panel:
                content
                    .frame(
                        maxWidth: min(containerSize.width - 20, 460),
                        maxHeight: min(containerSize.height * maxHeightRatio, isCentered ? 680 : 720),
                        alignment: .top
                    )
                    .background(PhonePanelBackground(cornerRadius: PHONE_PANEL_RADIUS, tone: tone))
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity,
                        alignment: isCentered ? .center : .bottom
                    )
                    .padding(.horizontal, 10)
                    .padding(.vertical, isCentered ? 18 : max(12, containerSize.height * 0.022))

            case .fullScreen:
                ZStack {
                    Group {
                        if solidBlackBackdrop {
                            Color.black
                        } else {
                            LinearGradient(
                                colors: [
                                    tone.fillTop.opacity(0.99),
                                    tone.fillBottom.opacity(1)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                    }
                    .ignoresSafeArea()

                    if !solidBlackBackdrop {
                        LinearGradient(
                            colors: [
                                Color.black.opacity(0.16),
                                Color.clear,
                                PHONE_DUST_TINT.opacity(0.08)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .blendMode(.multiply)
                        .ignoresSafeArea()
                    }

                    content
                        .frame(
                            maxWidth: solidBlackBackdrop ? .infinity : min(containerSize.width - 36, 420),
                            maxHeight: .infinity,
                            alignment: .top
                        )
                        .padding(.horizontal, solidBlackBackdrop ? 0 : 18)
                        .padding(.top, solidBlackBackdrop ? 0 : max(28, containerSize.height * 0.058))
                        .padding(.bottom, solidBlackBackdrop ? 0 : max(26, containerSize.height * 0.05))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .simultaneousGesture(
                    TapGesture().onEnded {
                        onTapDismiss?()
                    }
                )
            }
        }
    }
}

/// Deep black manuscript backdrop (matches home dial void; no brown “reading” gradient).
private let PHONE_HIJRI_MONTHS_PAGE_BG = Color(red: 0.018, green: 0.018, blue: 0.019)

private let PHONE_HIJRI_MONTHS_IVORY = Color(red: 0.93, green: 0.91, blue: 0.86)

private let PHONE_HIJRI_MONTHS_IVORY_DIM = Color(red: 0.70, green: 0.67, blue: 0.62)

private let PHONE_HIJRI_MONTHS_GOLD_RULE = Color(red: 0.58, green: 0.48, blue: 0.36)

/// Same blue as the last-third glow on the ring (`RingView` 0.231, 0.51, 0.965).
private let PHONE_LAST_THIRD_GLOW = Color(red: 0.231, green: 0.51, blue: 0.965)

/// Muharram, Rajab, Dhul-Qa'dah, Dhul-Hijjah.
private let phoneSacredHijriMonths: Set<Int> = [1, 7, 11, 12]

private struct HijriManuscriptRosetteGlyph: View {
    var body: some View {
        Image("HijriOrnamentDivider")
            .resizable()
            .scaledToFit()
            .frame(width: 26, height: 26)
            .accessibilityHidden(true)
    }
}

private struct HijriManuscriptRule: View {
    let maxWidth: CGFloat

    var body: some View {
        HStack(spacing: 7) {
            Rectangle()
                .fill(PHONE_HIJRI_MONTHS_GOLD_RULE.opacity(0.38))
                .frame(height: 0.5)
                .frame(maxWidth: .infinity)
            Circle()
                .fill(PHONE_HIJRI_MONTHS_GOLD_RULE.opacity(0.72))
                .frame(width: 2.5, height: 2.5)
            HijriManuscriptRosetteGlyph()
            Circle()
                .fill(PHONE_HIJRI_MONTHS_GOLD_RULE.opacity(0.72))
                .frame(width: 2.5, height: 2.5)
            Rectangle()
                .fill(PHONE_HIJRI_MONTHS_GOLD_RULE.opacity(0.38))
                .frame(height: 0.5)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: maxWidth)
        .accessibilityHidden(true)
    }
}

private struct PhoneHijriMonthsSheetView: View {
    let snapshot: ComputedIslamicDay
    let containerSize: CGSize
    let onDismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sacredGlowBright = false

    private var sacredGlowOpacity: Double {
        if reduceMotion { return 0.7 }
        return sacredGlowBright ? 0.62 : 0.08
    }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let safeTop = geo.safeAreaInsets.top
            let safeBottom = geo.safeAreaInsets.bottom
            let ayahSize = min(w * 0.078, 29)
            let englishSize = min(w * 0.041, 17)
            let monthNameSize = min(w * 0.043, 16.5) * (AppLanguage.isRightToLeft ? phoneArabicScriptScale : 1)
            let monthNumSize = min(w * 0.034, 12.5)
            let ruleWidth = min(w - 56, 300)

            ZStack {
                PHONE_HIJRI_MONTHS_PAGE_BG
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .center, spacing: 0) {
                        Text(PHONE_INSIGHT_AYAH_AR)
                            .font(phoneArabicFont(size: ayahSize, weight: .regular))
                            .foregroundColor(Color(red: 201 / 255, green: 160 / 255, blue: 106 / 255))
                            .multilineTextAlignment(.center)
                            .lineSpacing(10)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: min(w - 44, 382))
                            .padding(.top, safeTop + 18)
                            .padding(.bottom, 34)

                        if let translation = Scripture.translation(id: "quran.9.36", fallback: PHONE_INSIGHT_AYAH_EN) {
                            Text(translation)
                                .font(
                                    AppLanguage.isRightToLeft
                                        ? phoneArabicFont(size: englishSize * phoneArabicScriptScale, weight: .regular)
                                        : .system(size: englishSize, weight: .regular, design: .serif)
                                )
                                .foregroundColor(PHONE_HIJRI_MONTHS_IVORY_DIM)
                                .multilineTextAlignment(.center)
                                .lineSpacing(6)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: min(w - 52, 348))
                                .padding(.bottom, 42)
                        }

                        HijriManuscriptRule(maxWidth: ruleWidth)
                            .padding(.horizontal, 28)
                            .padding(.bottom, 20)

                        Text(L10n.t("hijriMonths"))
                            .font(.system(size: min(w * 0.032, 12.5), weight: .medium, design: .default))
                            .tracking(3.4)
                            .textCase(.uppercase)
                            .foregroundColor(PHONE_ANTIQUE_GOLD.opacity(0.9))
                            .padding(.bottom, 30)

                        HStack(alignment: .top, spacing: max(22, w * 0.055)) {
                            VStack(alignment: .leading, spacing: 16) {
                                ForEach(0..<6, id: \.self) { index in
                                    monthRow(index: index, w: w, monthNameSize: monthNameSize, monthNumSize: monthNumSize, glowOpacity: sacredGlowOpacity)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 16) {
                                ForEach(6..<12, id: \.self) { index in
                                    monthRow(index: index, w: w, monthNameSize: monthNameSize, monthNumSize: monthNumSize, glowOpacity: sacredGlowOpacity)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxWidth: min(w - 40, 420))
                        .padding(.bottom, max(40, safeBottom + 28))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .simultaneousGesture(
                TapGesture().onEnded {
                    onDismiss()
                }
            )
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                    sacredGlowBright = true
                }
            }
        }
        .frame(width: containerSize.width, height: containerSize.height)
    }

    @ViewBuilder
    private func monthRow(index: Int, w: CGFloat, monthNameSize: CGFloat, monthNumSize: CGFloat, glowOpacity: Double) -> some View {
        let storedMonth = L10n.hijriMonthName(index: index)
        let monthName = AppLanguage.code == "en" ? phoneSentenceCaseMonth(storedMonth) : storedMonth
        let isCurrentMonth = snapshot.hijriDate.monthNumber == index + 1
        let isSacred = phoneSacredHijriMonths.contains(index + 1)
        let num = String(format: "%02d", index + 1)

        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(num)
                .font(.system(size: monthNumSize, weight: .medium, design: .default))
                .foregroundColor(
                    isCurrentMonth
                        ? PHONE_ANTIQUE_GOLD.opacity(0.88)
                        : PHONE_HIJRI_MONTHS_IVORY_DIM.opacity(0.52)
                )
                .monospacedDigit()
                .frame(width: max(26, w * 0.07), alignment: .trailing)

            Text(monthName)
                .font(
                    AppLanguage.isRightToLeft
                        ? phoneArabicFont(size: monthNameSize, weight: .regular)
                        : .system(size: monthNameSize, weight: .regular, design: .serif)
                )
                .foregroundColor(isCurrentMonth ? PHONE_ANTIQUE_GOLD : PHONE_HIJRI_MONTHS_IVORY)
                .lineLimit(2)
                .minimumScaleFactor(0.78)
                .multilineTextAlignment(.leading)
                .background {
                    if isSacred {
                        GeometryReader { geo in
                            Ellipse()
                                .fill(PHONE_LAST_THIRD_GLOW.opacity(0.55))
                                .frame(width: geo.size.width + 28, height: 34)
                                .position(x: geo.size.width / 2 + 6, y: geo.size.height / 2)
                                .blur(radius: 6)
                                .opacity(glowOpacity)
                        }
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    }
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct PhoneNotificationOverlayView: View {
    let text: String
    let containerSize: CGSize

    private var messageFontSize: CGFloat {
        min(containerSize.width * 0.043, 18)
    }

    private var messageFont: Font {
        phoneTextFont(size: messageFontSize, weight: .medium)
    }

    private var translationTop: CGFloat {
        let ayahTop = containerSize.height * 0.019
        let ayahFontSize = min(containerSize.width * 0.058, 24)
        return ayahTop + ayahFontSize * 2.45 + containerSize.height * 0.02
    }

    var body: some View {
        Text(text)
            .font(messageFont)
            .foregroundColor(PHONE_SOFT_WHITE.opacity(0.98))
            .multilineTextAlignment(.center)
            .lineSpacing(containerSize.height * 0.0045)
            .tracking(messageFontSize * 0.01)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: min(containerSize.width - 76, 328))
            .shadow(color: Color.black.opacity(0.22), radius: 2, x: 0, y: 1)
            .padding(.top, translationTop)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, alignment: .center)
    }
}

private struct PhoneCurrentCueView: View {
    let text: String
    let containerSize: CGSize
    let isEmphasized: Bool

    private var messageFontSize: CGFloat {
        min(containerSize.width * 0.041, 17)
    }

    private var messageFont: Font {
        phoneTextFont(size: messageFontSize, weight: .medium)
    }

    private var translationTop: CGFloat {
        let ayahTop = containerSize.height * 0.019
        let ayahFontSize = min(containerSize.width * 0.058, 24)
        return ayahTop + ayahFontSize * 2.45 + containerSize.height * 0.02
    }

    var body: some View {
        Text(text)
            .font(messageFont)
            .foregroundColor(PHONE_SOFT_WHITE.opacity(isEmphasized ? 0.96 : 0.78))
            .multilineTextAlignment(.center)
            .lineSpacing(containerSize.height * 0.004)
            .tracking(messageFontSize * 0.008)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: min(containerSize.width - 84, 336))
            .shadow(color: Color.black.opacity(isEmphasized ? 0.3 : 0.18), radius: isEmphasized ? 3 : 1.5, x: 0, y: 1)
            .shadow(
                color: PHONE_ANTIQUE_GOLD.opacity(isEmphasized ? 0.12 : 0),
                radius: isEmphasized ? 10 : 0
            )
            .scaleEffect(isEmphasized ? 1.015 : 1)
            .padding(.top, translationTop)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, alignment: .center)
    }
}

private struct PhoneSecondaryScreenContainer: View {
    let screen: PhoneSecondaryScreen
    let snapshot: ComputedIslamicDay
    let containerSize: CGSize
    let onShowDalil: (String) -> Void
    let onShowTechnical: (String) -> Void
    let onDismiss: () -> Void

    var body: some View {
        switch screen {
        case .hijri:
            PhoneHijriMonthsSheetView(
                snapshot: snapshot,
                containerSize: containerSize,
                onDismiss: onDismiss
            )
        case .dalil(let title):
            PhoneSectorTitleSpotlightView(
                title: title,
                containerSize: containerSize,
                mode: .dalil,
                onDismiss: onDismiss,
                onShowTechnical: { onShowTechnical(title) },
                onReturnToDalil: {}
            )
        case .technical(let title):
            PhoneSectorTitleSpotlightView(
                title: title,
                containerSize: containerSize,
                mode: .technical,
                onDismiss: onDismiss,
                onShowTechnical: {},
                onReturnToDalil: { onShowDalil(title) }
            )
        }
    }
}

// MARK: - Dalil (evidence) reading chrome

private enum PhoneDalilChrome {
    static let arabicIvory = Color(red: 0.949, green: 0.922, blue: 0.867) // #F2EBDD
    static let englishMist = Color(red: 0.847, green: 0.812, blue: 0.757) // #D8CFC1
    static let accentGold = Color(red: 199 / 255, green: 161 / 255, blue: 91 / 255) // #C7A15B

    private static let sectionLabels = [
        "الدَّلِيلُ الأَوَّلُ",
        "الدَّلِيلُ الثَّانِي",
        "الدَّلِيلُ الثَّالِثُ",
        "الدَّلِيلُ الرَّابِعُ",
        "الدَّلِيلُ الْخَامِسُ",
        "الدَّلِيلُ السَّادِسُ",
        "الدَّلِيلُ السَّابِعُ",
        "الدَّلِيلُ الثَّامِنُ",
    ]

    static func sectionLabel(at index: Int) -> String {
        guard index >= 0, index < sectionLabels.count else { return sectionLabels[0] }
        return sectionLabels[index]
    }
}

private struct DalilDiamondGlyph: View {
    var body: some View {
        Rectangle()
            .fill(PhoneDalilChrome.accentGold.opacity(0.88))
            .frame(width: 3, height: 3)
            .rotationEffect(.degrees(45))
    }
}

private struct DalilSectionLabelRow: View {
    let index: Int
    let layoutWidth: CGFloat

    private var labelSize: CGFloat {
        min(layoutWidth * 0.038, 14.5)
    }

    var body: some View {
        HStack(spacing: 9) {
            DalilDiamondGlyph()
            Text(PhoneDalilChrome.sectionLabel(at: index))
                .font(.system(size: labelSize, weight: .medium, design: .default))
                .tracking(0.6)
                .foregroundStyle(PhoneDalilChrome.accentGold.opacity(0.92))
            DalilDiamondGlyph()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, index == 0 ? 8 : 36)
        .padding(.bottom, 22)
        .accessibilityHidden(true)
    }
}

private struct DalilOrnamentalRule: View {
    let maxWidth: CGFloat

    var body: some View {
        HStack(spacing: 7) {
            Rectangle()
                .fill(PhoneDalilChrome.accentGold.opacity(0.25))
                .frame(height: 0.5)
                .frame(maxWidth: .infinity)
            Circle()
                .fill(PhoneDalilChrome.accentGold.opacity(0.72))
                .frame(width: 2.5, height: 2.5)
            Image("HijriOrnamentDivider")
                .resizable()
                .scaledToFit()
                .frame(width: 26, height: 26)
                .opacity(0.92)
            Circle()
                .fill(PhoneDalilChrome.accentGold.opacity(0.72))
                .frame(width: 2.5, height: 2.5)
            Rectangle()
                .fill(PhoneDalilChrome.accentGold.opacity(0.25))
                .frame(height: 0.5)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: maxWidth)
        .accessibilityHidden(true)
    }
}

private struct PhoneSectorTitleSpotlightView: View {
    let title: String
    let containerSize: CGSize
    let mode: PhoneReadingScreenMode
    let onDismiss: () -> Void
    let onShowTechnical: () -> Void
    let onReturnToDalil: () -> Void

    private struct ReadingPassage: Identifiable {
        let id: String
        let arabic: String
        let english: String
        let source: String?
    }

    private struct TechnicalLine: Identifiable {
        let id: String
        let label: String
        let detail: String
    }

    private struct TechnicalSectionEntry: Identifiable {
        let id: String
        let heading: String
        let lines: [TechnicalLine]
    }

    private var isPrayerTimingGroup: Bool {
        PHONE_JIBRIL_GROUP_ONE.contains(title)
    }

    private var isJumuah: Bool {
        title == "Jumu'ah"
    }

    private var isSunDayGroup: Bool {
        PHONE_JIBRIL_GROUP_TWO.contains(title)
    }

    private var isLastThird: Bool {
        title == "Last 3rd"
    }

    private var readingPassages: [ReadingPassage] {
        if isJumuah {
            return [
                ReadingPassage(
                    id: "jumuah_ayah",
                    arabic: PHONE_JUMUAH_AYAH_AR,
                    english: Scripture.display(id: "quran.62.9", fallback: PHONE_JUMUAH_AYAH_EN),
                    source: nil
                ),
                ReadingPassage(
                    id: "jumuah_one",
                    arabic: PHONE_JUMUAH_HADITH_ONE_AR,
                    english: Scripture.display(id: "hadith.abudawud.1067", fallback: PHONE_JUMUAH_HADITH_ONE_EN),
                    source: "Sunan Abi Dawud 1067"
                ),
                ReadingPassage(
                    id: "jumuah_two",
                    arabic: PHONE_JUMUAH_HADITH_TWO_AR,
                    english: Scripture.display(id: "hadith.muslim.857", fallback: PHONE_JUMUAH_HADITH_TWO_EN),
                    source: "Sahih Muslim 857"
                ),
                ReadingPassage(
                    id: "jumuah_three",
                    arabic: PHONE_JUMUAH_HADITH_THREE_AR,
                    english: Scripture.display(id: "hadith.bukhari.937", fallback: PHONE_JUMUAH_HADITH_THREE_EN),
                    source: "Sahih al-Bukhari 937"
                )
            ]
        }

        if isPrayerTimingGroup {
            return [
                ReadingPassage(
                    id: "jibril",
                    arabic: PHONE_JIBRIL_HADITH_AR,
                    english: Scripture.display(id: "hadith.abudawud.393", fallback: PHONE_JIBRIL_HADITH_EN),
                    source: "Sunan Abi Dawud 393"
                ),
                ReadingPassage(
                    id: "isha_end",
                    arabic: PHONE_ISHA_END_HADITH_AR,
                    english: Scripture.display(id: "hadith.abudawud.396", fallback: PHONE_ISHA_END_HADITH_EN),
                    source: "Sunan Abi Dawud 396"
                )
            ]
        }

        if isSunDayGroup {
            return [
                ReadingPassage(
                    id: "duha_one",
                    arabic: PHONE_DUHA_HADITH_ONE_AR,
                    english: Scripture.display(id: "hadith.tirmidhi.475", fallback: PHONE_DUHA_HADITH_ONE_EN),
                    source: "Jami` at-Tirmidhi 475"
                ),
                ReadingPassage(
                    id: "duha_two",
                    arabic: PHONE_DUHA_HADITH_TWO_AR,
                    english: Scripture.display(id: "hadith.muslim.720", fallback: PHONE_DUHA_HADITH_TWO_EN),
                    source: "Sahih Muslim 720"
                ),
                ReadingPassage(
                    id: "duha_three",
                    arabic: PHONE_DUHA_HADITH_THREE_AR,
                    english: Scripture.display(id: "hadith.muslim.832", fallback: PHONE_DUHA_HADITH_THREE_EN),
                    source: "Sahih Muslim 832"
                )
            ]
        }

        if isLastThird {
            return [
                ReadingPassage(
                    id: "last_third",
                    arabic: PHONE_LAST_THIRD_HADITH_AR,
                    english: Scripture.display(id: "hadith.muslim.758", fallback: PHONE_LAST_THIRD_HADITH_EN),
                    source: "Sahih Muslim 758"
                )
            ]
        }

        if title == "Ayyam al-Bid" {
            return [
                ReadingPassage(
                    id: "ayyam_one",
                    arabic: PHONE_AYYAM_HADITH_ONE_AR,
                    english: Scripture.display(id: "hadith.abudawud.2449", fallback: PHONE_AYYAM_HADITH_ONE_EN),
                    source: "Sunan Abi Dawud 2449 · Sahih (Al-Albani)"
                ),
                ReadingPassage(
                    id: "ayyam_two",
                    arabic: PHONE_AYYAM_HADITH_TWO_AR,
                    english: Scripture.display(id: "hadith.tirmidhi.761", fallback: PHONE_AYYAM_HADITH_TWO_EN),
                    source: "Jami` at-Tirmidhi 761 · Hasan"
                ),
                ReadingPassage(
                    id: "ayyam_three",
                    arabic: PHONE_AYYAM_HADITH_THREE_AR,
                    english: Scripture.display(id: "hadith.nasai.2345", fallback: PHONE_AYYAM_HADITH_THREE_EN),
                    source: "Sunan an-Nasa'i 2345"
                )
            ]
        }

        return []
    }

    private func technicalSection(id: String, heading: String, key: String) -> TechnicalSectionEntry {
        TechnicalSectionEntry(
            id: id,
            heading: heading,
            lines: [
                TechnicalLine(id: "\(id)_start", label: L10n.t("start"), detail: L10n.t("technical.\(key).start")),
                TechnicalLine(id: "\(id)_end", label: L10n.t("end"), detail: L10n.t("technical.\(key).end")),
            ]
        )
    }

    private var technicalSections: [TechnicalSectionEntry] {
        if isPrayerTimingGroup {
            return [
                technicalSection(id: "dhuhr", heading: L10n.sectorProse("Dhuhr"), key: "dhuhr"),
                technicalSection(id: "asr", heading: L10n.sectorProse("Asr"), key: "asr"),
                technicalSection(id: "maghrib", heading: L10n.sectorProse("Maghrib"), key: "maghrib"),
                technicalSection(id: "isha", heading: L10n.sectorProse("Isha"), key: "isha"),
                technicalSection(id: "fajr", heading: L10n.sectorProse("Fajr"), key: "fajr"),
            ]
        }

        if isSunDayGroup {
            return [
                technicalSection(id: "sunrise", heading: L10n.sectorProse("Shuruq"), key: "sunrise"),
                technicalSection(id: "duha", heading: L10n.sectorProse("Duha"), key: "duha"),
                technicalSection(id: "midday", heading: L10n.sectorProse("Istiwa"), key: "midday"),
            ]
        }

        if isLastThird {
            return [technicalSection(id: "last_third", heading: L10n.sectorProse("Last 3rd"), key: "lastThird")]
        }

        return []
    }

    private func sectionLink(_ text: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(phoneMetadataFont(containerSize: containerSize))
                .foregroundColor(PHONE_MUTED_META.opacity(0.94))
                .tracking(0.15)
                .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
    }

    private func technicalLine(label: String, detail: String) -> some View {
        (
            Text("\(label): ")
                .font(phoneTextFont(size: min(containerSize.width * 0.041, 15.5), weight: .semibold))
                .foregroundColor(PHONE_SACRED_WHITE.opacity(0.92))
            +
            Text(detail)
                .font(phoneTextFont(size: min(containerSize.width * 0.043, 16), weight: .regular))
                .foregroundColor(PHONE_SOFT_WHITE.opacity(0.92))
        )
        .lineSpacing(min(containerSize.width * 0.015, 5.5))
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func dalilSourceDisplay(_ raw: String) -> String {
        let t = L10n.localizeSourceLine(raw.trimmingCharacters(in: .whitespacesAndNewlines))
        if t.hasPrefix("—") || t.hasPrefix("–") || t.hasPrefix("-") { return t }
        return "— \(t)"
    }

    @ViewBuilder
    private func dalilTopBar(safeTop: CGFloat) -> some View {
        let titleSize = min(containerSize.width * 0.048, 19)
        let chevSize = min(containerSize.width * 0.042, 17)
        ZStack {
            HStack {
                Button {
                    phoneSelectionHaptic()
                    onDismiss()
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: chevSize, weight: .medium))
                        .foregroundStyle(PhoneDalilChrome.arabicIvory.opacity(0.95))
                }
                .buttonStyle(.plain)
                Spacer()
            }
            Text(L10n.t("dalil"))
                .font(.system(size: titleSize, weight: .regular, design: .serif))
                .foregroundStyle(PhoneDalilChrome.arabicIvory.opacity(0.96))
        }
        .padding(.horizontal, 18)
        .padding(.top, max(safeTop + 6, 16))
        .padding(.bottom, 14)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(PhoneDalilChrome.accentGold.opacity(0.25))
                .frame(height: 0.55)
        }
    }

    @ViewBuilder
    private func dalilEntryView(entryIndex: Int, passage: ReadingPassage) -> some View {
        let layoutWidth = containerSize.width
        let arabicSize = min(layoutWidth * 0.09, 40)
        let englishSize = min(layoutWidth * 0.048, 21)
        let sourceSize = min(layoutWidth * 0.04, 14.5)
        let isLongEnglish = passage.english.count >= 220

        VStack(alignment: .center, spacing: 0) {
            DalilSectionLabelRow(index: entryIndex, layoutWidth: layoutWidth)

            Text(passage.arabic)
                .font(phoneArabicFont(size: arabicSize, weight: .regular))
                .foregroundStyle(PhoneDalilChrome.arabicIvory)
                .multilineTextAlignment(.center)
                .lineSpacing(min(layoutWidth * 0.028, 11))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: min(layoutWidth - 40, 400))
                .padding(.bottom, 28)

            if !passage.english.isEmpty {
                Text(passage.english)
                    .font(.system(size: englishSize, weight: .regular, design: .serif))
                    .foregroundStyle(PhoneDalilChrome.englishMist)
                    .multilineTextAlignment(isLongEnglish ? .leading : .center)
                    .lineSpacing(min(layoutWidth * 0.022, 9))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(
                        maxWidth: min(layoutWidth - 52, isLongEnglish ? 340 : 380),
                        alignment: isLongEnglish ? .leading : .center
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 20)
            }

            if let source = passage.source {
                Text(dalilSourceDisplay(source))
                    .font(
                        AppLanguage.isRightToLeft
                            ? phoneArabicFont(size: sourceSize, weight: .medium)
                            : .system(size: sourceSize, weight: .medium, design: .serif)
                    )
                    .foregroundStyle(PhoneDalilChrome.accentGold.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: min(layoutWidth - 44, 360))
                    .padding(.bottom, 4)
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func dalilContent() -> some View {
        let ruleWidth = min(containerSize.width - 56, 300)
        VStack(alignment: .center, spacing: 0) {
            ForEach(Array(readingPassages.enumerated()), id: \.element.id) { index, passage in
                dalilEntryView(entryIndex: index, passage: passage)
                if index < readingPassages.count - 1 {
                    DalilOrnamentalRule(maxWidth: ruleWidth)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 36)
                        .padding(.bottom, 8)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 22)
        .padding(.top, 12)
        .padding(.bottom, 36)
    }

    private func technicalDetailsLink() -> some View {
        sectionLink(L10n.t("technicalDetails")) {
            phoneSelectionHaptic()
            onShowTechnical()
        }
    }

    private func meaningLink() -> some View {
        sectionLink("← Meaning") {
            phoneSelectionHaptic()
            onReturnToDalil()
        }
    }

    @ViewBuilder
    private func technicalDetailsContent() -> some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .center) {
                meaningLink()
                Spacer()
            }

            Text(L10n.t("technicalDetails"))
                .font(phoneMetadataFont(containerSize: containerSize))
                .foregroundColor(PHONE_MUTED_META.opacity(0.94))
                .tracking(0.2)
                .multilineTextAlignment(.leading)

            ForEach(technicalSections) { section in
                VStack(alignment: .leading, spacing: 10) {
                    Text(section.heading)
                        .font(phoneDisplayFont(size: min(containerSize.width * 0.053, 20), weight: .semibold))
                        .foregroundColor(PHONE_SACRED_WHITE.opacity(0.95))
                        .multilineTextAlignment(.leading)

                    VStack(alignment: .leading, spacing: 7) {
                        ForEach(section.lines) { line in
                            technicalLine(label: line.label, detail: line.detail)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, section.id == technicalSections.last?.id ? 0 : 3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(.horizontal, PHONE_PANEL_HORIZONTAL_PADDING)
        .padding(.vertical, 18)
    }

    var body: some View {
        GeometryReader { geo in
            PhoneOverlaySheet(
                containerSize: containerSize,
                maxHeightRatio: mode == .technical ? 0.94 : 0.88,
                isCentered: true,
                tone: .reading,
                style: mode == .dalil ? .fullScreen : .panel,
                solidBlackBackdrop: mode == .dalil,
                onTapDismiss: mode == .dalil ? onDismiss : nil
            ) {
                Group {
                    if mode == .dalil {
                        VStack(spacing: 0) {
                            dalilTopBar(safeTop: geo.safeAreaInsets.top)
                            ScrollView(showsIndicators: false) {
                                dalilContent()
                            }
                        }
                    } else {
                        ScrollView(showsIndicators: false) {
                            technicalDetailsContent()
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .top)
            }
        }
        .frame(width: containerSize.width, height: containerSize.height)
    }
}

#if DEBUG
// MARK: - Shake detector (debug Time Travel)

private struct ShakeDetectorView: UIViewRepresentable {
    var onShake: () -> Void
    
    func makeUIView(context: Context) -> ShakeDetectingUIView {
        let v = ShakeDetectingUIView()
        v.onShake = onShake
        return v
    }
    
    func updateUIView(_ uiView: ShakeDetectingUIView, context: Context) {
        uiView.onShake = onShake
    }
}

private class ShakeDetectingUIView: UIView {
    var onShake: (() -> Void)?
    
    override var canBecomeFirstResponder: Bool { true }
    
    override func didMoveToWindow() {
        super.didMoveToWindow()
        DispatchQueue.main.async { [weak self] in
            _ = self?.becomeFirstResponder()
        }
    }
    
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            onShake?()
        }
        super.motionEnded(motion, with: event)
    }
}

// MARK: - Time Travel sheet (debug)

private struct TimeTravelSheet: View {
    @Binding var monthOffset: Int
    @Binding var dayOffset: Int
    @Binding var hourOffset: Double
    @Binding var timeOffsetMs: Int64
    let currentHijriDay: Int
    let onDebugPush: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    
    private func applyOffset() {
        let totalDays = Int64(monthOffset) * 30 + Int64(dayOffset)
        timeOffsetMs = totalDays * MS_PER_DAY + Int64(hourOffset * Double(MS_PER_HOUR))
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Shake to open • Debug Time Travel")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Section("Months") {
                    HStack {
                        Slider(value: Binding(
                            get: { Double(monthOffset) },
                            set: { monthOffset = Int($0); applyOffset() }
                        ), in: -6...6, step: 1)
                        Text(monthOffset == 0 ? "0" : "\(monthOffset > 0 ? "+" : "")\(monthOffset)m")
                            .font(.system(.body, design: .monospaced))
                            .frame(width: 36, alignment: .trailing)
                    }
                }
                Section("Days") {
                    HStack {
                        Slider(value: Binding(
                            get: { Double(dayOffset) },
                            set: { dayOffset = Int($0); applyOffset() }
                        ), in: -15...15, step: 1)
                        Text(dayOffset == 0 ? "0" : "\(dayOffset > 0 ? "+" : "")\(dayOffset)d")
                            .font(.system(.body, design: .monospaced))
                            .frame(width: 36, alignment: .trailing)
                    }
                }
                Section("Hours") {
                    HStack {
                        Slider(value: Binding(
                            get: { hourOffset },
                            set: { hourOffset = $0; applyOffset() }
                        ), in: -12...12, step: 0.5)
                        Text(hourOffset == 0 ? "0" : "\(hourOffset > 0 ? "+" : "")\(hourOffset, specifier: "%.1f")h")
                            .font(.system(.body, design: .monospaced))
                            .frame(width: 44, alignment: .trailing)
                    }
                }
                Section {
                    HStack {
                        Text("Day \(currentHijriDay)")
                            .fontWeight(.medium)
                        Spacer()
                        if let onDebugPush {
                            Button("Push") {
                                onDebugPush()
                            }
                            .fontWeight(.semibold)
                            .foregroundColor(Colors.neutralHeadingWhite)
                        }
                        Button("Now") {
                            monthOffset = 0
                            dayOffset = 0
                            hourOffset = 0
                            timeOffsetMs = 0
                            dismiss()
                        }
                        .fontWeight(.semibold)
                        .foregroundColor(Colors.primaryGold)
                    }
                }
            }
            .navigationTitle("Time Travel")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.black)
        }
    }
}
#endif

// MARK: - Phase guidance header (above dial)

private enum PhaseGuidancePalette {
    static let sandPrimary = Color(red: 201 / 255, green: 160 / 255, blue: 106 / 255)
    static let sandSoft = Color(red: 184 / 255, green: 145 / 255, blue: 97 / 255)
}

private struct PhaseGuidanceDivider: View {
    let lineColor: Color
    let layoutWidth: CGFloat

    private var contentWidth: CGFloat {
        min(layoutWidth - PHONE_HOME_EDGE_INSET * 2, min(layoutWidth - 40, 352))
    }

    var body: some View {
        HStack(spacing: 7) {
            Rectangle()
                .fill(lineColor)
                .frame(height: 0.5)
                .frame(maxWidth: .infinity)
            Circle()
                .fill(PHONE_HIJRI_MONTHS_GOLD_RULE.opacity(0.72))
                .frame(width: 2.5, height: 2.5)
            PhaseGuidanceRosette()
            Circle()
                .fill(PHONE_HIJRI_MONTHS_GOLD_RULE.opacity(0.72))
                .frame(width: 2.5, height: 2.5)
            Rectangle()
                .fill(lineColor)
                .frame(height: 0.5)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: contentWidth)
    }
}

private struct PhaseGuidanceRosette: View {
    var body: some View {
        Image("HijriOrnamentDivider")
            .resizable()
            .scaledToFit()
            .frame(width: 26, height: 26)
            .opacity(0.92)
            .accessibilityHidden(true)
    }
}

private func phaseGuidanceContainsArabicScript(_ string: String) -> Bool {
        string.unicodeScalars.contains { scalar in
            let v = scalar.value
            return (0x0600 ... 0x06FF).contains(v)
                || (0x0750 ... 0x077F).contains(v)
                || (0x08A0 ... 0x08FF).contains(v)
                || (0xFB50 ... 0xFDFF).contains(v)
                || (0xFE70 ... 0xFEFF).contains(v)
        }
    }

private struct PhaseGuidanceHeader: View {
    var modeLabel: String = L10n.t("observe")
    var guidanceText: String
    var layoutWidth: CGFloat
    var layoutHeight: CGFloat

    private var contentWidth: CGFloat {
        min(layoutWidth - PHONE_HOME_EDGE_INSET * 2, min(layoutWidth - 40, 352))
    }

    private var overlineSize: CGFloat {
        min(layoutWidth * 0.028, 11)
    }

    private var mainSize: CGFloat {
        min(layoutWidth * 0.052, 21)
    }

    /// Slightly larger serif for Arabic lead line (e.g. Taqabbal).
    private var arabicLeadSize: CGFloat {
        min(mainSize * 1.12, mainSize + 2.5)
    }

    private var overlineTracking: CGFloat { 3.8 }

    private var mainLineSpacing: CGFloat {
        max(2.5, min(4.5, layoutHeight * 0.0038))
    }

    private var arabicLeadSplit: (arabic: String, latin: String)? {
        let lines = guidanceText.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        guard lines.count >= 2, let first = lines.first else { return nil }
        guard phaseGuidanceContainsArabicScript(first) else { return nil }
        let rest = lines.dropFirst().joined(separator: "\n")
        return (first, rest)
    }

    var body: some View {
        VStack(spacing: 0) {
            if !modeLabel.isEmpty {
                Text(modeLabel.uppercased())
                    .font(
                        AppLanguage.isRightToLeft
                            ? phoneArabicFont(size: overlineSize * 1.55, weight: .regular)
                            : .system(size: overlineSize, weight: .medium, design: .default)
                    )
                    .tracking(AppLanguage.isRightToLeft ? 0 : overlineTracking)
                    .foregroundStyle(PhaseGuidancePalette.sandSoft.opacity(0.88))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: contentWidth)

                Spacer()
                    .frame(height: 12)
            }

            if let split = arabicLeadSplit {
                VStack(alignment: .center, spacing: mainLineSpacing) {
                    Text(split.arabic)
                        .font(phoneArabicFont(size: arabicLeadSize))
                        .foregroundStyle(PhaseGuidancePalette.sandPrimary)
                        .multilineTextAlignment(.center)
                        .environment(\.layoutDirection, .rightToLeft)
                        .lineLimit(3)
                        .minimumScaleFactor(0.86)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: contentWidth)

                    Text(split.latin)
                        .font(.system(size: mainSize, weight: .regular, design: .serif))
                        .foregroundStyle(PhaseGuidancePalette.sandPrimary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(mainLineSpacing)
                        .lineLimit(8)
                        .minimumScaleFactor(0.86)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: contentWidth)
                }
            } else {
                Text(guidanceText)
                    .font(
                        AppLanguage.isRightToLeft
                            ? phoneArabicFont(size: mainSize * phoneArabicScriptScale, weight: .regular)
                            : .system(size: mainSize, weight: .regular, design: .serif)
                    )
                    .foregroundStyle(PhaseGuidancePalette.sandPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(mainLineSpacing)
                    .lineLimit(8)
                    .minimumScaleFactor(0.86)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: contentWidth)
            }
        }
        .frame(maxWidth: layoutWidth)
        .animation(.easeInOut(duration: 0.42), value: guidanceText)
        .animation(.easeInOut(duration: 0.42), value: modeLabel)
    }
}

#Preview {
    ContentView()
}
