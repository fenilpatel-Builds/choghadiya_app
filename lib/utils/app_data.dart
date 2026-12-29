import '../models/choghadiya_model.dart';

enum AppLanguage { en, gu, hi }

class AppStrings {
  static String langCode(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'EN',
    AppLanguage.gu => 'ગુ',
    AppLanguage.hi => 'हिं',
  };

  static String appTitle(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Current Choghadiya',
    AppLanguage.gu => 'આજનું ચોઘડિયું',
    AppLanguage.hi => 'आज का चौघड़िया',
  };

  static String dayTab(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Day Choghadiya',
    AppLanguage.gu => 'દિવસના ચોઘડિયા',
    AppLanguage.hi => 'दिन का चौघड़िया',
  };

  static String nightTab(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Night Choghadiya',
    AppLanguage.gu => 'રાત્રિના ચોઘડિયા',
    AppLanguage.hi => 'रात्रि का चौघड़िया',
  };

  static String live(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'LIVE',
    AppLanguage.gu => 'ચાલુ',
    AppLanguage.hi => 'अभी',
  };

  static String now(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'NOW',
    AppLanguage.gu => 'હાલ',
    AppLanguage.hi => 'अभी',
  };

  static String endsIn(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Ends in',
    AppLanguage.gu => 'બાકી સમય',
    AppLanguage.hi => 'शेष समय',
  };

  static String backToToday(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Back to Live Today',
    AppLanguage.gu => 'આજના લાઇવ સમય પર જાઓ',
    AppLanguage.hi => 'आज के लाइव समय पर जाएं',
  };

  static String rahuKaal(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Rahu Kaal',
    AppLanguage.gu => 'રાહુ કાળ',
    AppLanguage.hi => 'राहु काल',
  };

  static String abhijitMuhurat(AppLanguage lang) => switch (lang) {
    AppLanguage.en => 'Abhijit Muhurat',
    AppLanguage.gu => 'અભિજીત મુહૂર્ત',
    AppLanguage.hi => 'अभिजीत मुहूर्त',
  };

  static String qualityLabel(ChoghadiyaQuality quality, AppLanguage lang) {
    return switch ((quality, lang)) {
      (ChoghadiyaQuality.auspicious, AppLanguage.en) => 'Auspicious',
      (ChoghadiyaQuality.auspicious, AppLanguage.gu) => 'શુભ',
      (ChoghadiyaQuality.auspicious, AppLanguage.hi) => 'शुभ',
      (ChoghadiyaQuality.neutral, AppLanguage.en) => 'Neutral / Travel',
      (ChoghadiyaQuality.neutral, AppLanguage.gu) => 'સામાન્ય / મુસાફરી',
      (ChoghadiyaQuality.neutral, AppLanguage.hi) => 'सामान्य / यात्रा',
      (ChoghadiyaQuality.inauspicious, AppLanguage.en) => 'Inauspicious',
      (ChoghadiyaQuality.inauspicious, AppLanguage.gu) => 'અશુભ',
      (ChoghadiyaQuality.inauspicious, AppLanguage.hi) => 'अशुभ',
    };
  }

  static String slotName(String englishName, AppLanguage lang) {
    if (lang == AppLanguage.en) return englishName;
    const gu = {
      'Amrit': 'અમૃત',
      'Shubh': 'શુભ',
      'Labh': 'લાભ',
      'Chal': 'ચલ',
      'Udveg': 'ઉદ્વેગ',
      'Kaal': 'કાળ',
      'Rog': 'રોગ',
    };
    const hi = {
      'Amrit': 'अमृत',
      'Shubh': 'शुभ',
      'Labh': 'लाभ',
      'Chal': 'चर',
      'Udveg': 'उद्वेग',
      'Kaal': 'काल',
      'Rog': 'रोग',
    };
    return (lang == AppLanguage.gu ? gu[englishName] : hi[englishName]) ??
        englishName;
  }

  static String slotSubtitle(String englishName, AppLanguage lang) {
    const en = {
      'Amrit': 'Best for all auspicious work',
      'Shubh': 'Good for ceremonies & new starts',
      'Labh': 'Ideal for business & financial gain',
      'Chal': 'Good for travel & movement',
      'Udveg': 'Avoid major decisions; stressful',
      'Kaal': 'Avoid new ventures; unfavorable',
      'Rog': 'Avoid health or major commitments',
    };
    const gu = {
      'Amrit': 'તમામ શુભ કાર્યો માટે શ્રેષ્ઠ',
      'Shubh': 'નવા કાર્યો અને પ્રસંગો માટે ઉત્તમ',
      'Labh': 'વેપાર અને આર્થિક લાભ માટે શ્રેષ્ઠ',
      'Chal': 'મુસાફરી અને ગતિશીલ કાર્યો માટે યોગ્ય',
      'Udveg': 'મોટા નિર્ણયો ટાળો; તણાવપૂર્ણ સમય',
      'Kaal': 'નવા કાર્યો ટાળો; પ્રતિકૂળ સમય',
      'Rog': 'આરોગ્ય કે મોટા કરારો માટે અયોગ્ય',
    };
    const hi = {
      'Amrit': 'सभी शुभ कार्यों के लिए सर्वोत्तम',
      'Shubh': 'समारोह और नई शुरुआत के लिए उत्तम',
      'Labh': 'व्यापार और आर्थिक लाभ के लिए श्रेष्ठ',
      'Chal': 'यात्रा और गतिशील कार्यों के लिए अच्छा',
      'Udveg': 'बड़े निर्णयों से बचें; तनावपूर्ण समय',
      'Kaal': 'नए कार्यों से बचें; प्रतिकूल समय',
      'Rog': 'स्वास्थ्य या बड़े संकल्पों से बचें',
    };
    return switch (lang) {
      AppLanguage.en => en[englishName] ?? '',
      AppLanguage.gu => gu[englishName] ?? '',
      AppLanguage.hi => hi[englishName] ?? '',
    };
  }
}
