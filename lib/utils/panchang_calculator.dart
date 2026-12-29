import 'dart:math';
import 'app_data.dart';

class FestivalItem {
  final DateTime date;
  final String name;
  final String tithiLabel;

  const FestivalItem({
    required this.date,
    required this.name,
    required this.tithiLabel,
  });
}

class TithiInfo {
  final DateTime date;
  final int tithiNumber; // 1..30 (1..15 = Sud, 16..30 = Vad)
  final bool isSud;
  final int pakshaDay; // 1..15
  final int gujaratiMonthIndex; // 0 = Kartak .. 11 = Aso
  final int vikramSamvat;
  final int rashiIndex; // 0 = Mesh .. 11 = Meen
  final int nakshatraIndex; // 0 = Ashwini .. 26 = Revati
  final bool isPanchak;
  final bool isVinchhudo;

  const TithiInfo({
    required this.date,
    required this.tithiNumber,
    required this.isSud,
    required this.pakshaDay,
    required this.gujaratiMonthIndex,
    required this.vikramSamvat,
    required this.rashiIndex,
    required this.nakshatraIndex,
    required this.isPanchak,
    required this.isVinchhudo,
  });

  bool get isPoonam => tithiNumber == 15;
  bool get isAmas => tithiNumber == 30;
  bool get isEkadashi => pakshaDay == 11;

  String get moonEmoji {
    if (isPoonam) return '🌕';
    if (isAmas) return '🌑';
    if (isSud) {
      if (pakshaDay <= 4) return '🌒';
      if (pakshaDay <= 10) return '🌓';
      return '🌔';
    } else {
      if (pakshaDay <= 4) return '🌖';
      if (pakshaDay <= 10) return '🌗';
      return '🌘';
    }
  }

  String rashiName(AppLanguage lang) {
    const en = [
      'Mesh',
      'Vrishabh',
      'Mithun',
      'Kark',
      'Sinh',
      'Kanya',
      'Tula',
      'Vrishchik',
      'Dhan',
      'Makar',
      'Kumbh',
      'Meen',
    ];
    const gu = [
      'મેષ',
      'વૃષભ',
      'મિથુન',
      'કર્ક',
      'સિંહ',
      'કન્યા',
      'તુલા',
      'વૃશ્ચિક',
      'ધન',
      'મકર',
      'કુંભ',
      'મીન',
    ];
    const hi = [
      'मेष',
      'वृषभ',
      'मिथुन',
      'कर्क',
      'सिंह',
      'कन्या',
      'तुला',
      'वृश्चिक',
      'धनु',
      'मकर',
      'कुंभ',
      'मीन',
    ];
    return switch (lang) {
      AppLanguage.en => en[rashiIndex],
      AppLanguage.gu => gu[rashiIndex],
      AppLanguage.hi => hi[rashiIndex],
    };
  }

  String nakshatraName(AppLanguage lang) {
    const en = [
      'Ashwini',
      'Bharani',
      'Krittika',
      'Rohini',
      'Mrigashira',
      'Ardra',
      'Punarvasu',
      'Pushya',
      'Ashlesha',
      'Magha',
      'Purva Phalguni',
      'Uttara Phalguni',
      'Hasta',
      'Chitra',
      'Swati',
      'Vishakha',
      'Anuradha',
      'Jyeshtha',
      'Mula',
      'Purva Ashadha',
      'Uttara Ashadha',
      'Shravana',
      'Dhanishta',
      'Shatabhisha',
      'Purva Bhadrapada',
      'Uttara Bhadrapada',
      'Revati',
    ];
    const gu = [
      'અશ્વિની',
      'ભરણી',
      'કૃતિકા',
      'રોહિણી',
      'મૃગશીર્ષ',
      'આર્દ્રા',
      'પુનર્વસુ',
      'પુષ્ય',
      'આશ્લેષા',
      'મઘા',
      'પૂર્વા ફાલ્ગુની',
      'ઉત્તરા ફાલ્ગુની',
      'હસ્ત',
      'ચિત્રા',
      'સ્વાતિ',
      'વિશાખા',
      'અનુરાધા',
      'જ્યેષ્ઠા',
      'મૂળ',
      'પૂર્વાષાઢા',
      'ઉત્તરાષાઢા',
      'શ્રવણ',
      'ધનિષ્ઠા',
      'શતભિષા',
      'પૂર્વા ભાદ્રપદ',
      'ઉત્તરા ભાદ્રપદ',
      'રેવતી',
    ];
    const hi = [
      'अश्विनी',
      'भरणी',
      'कृत्तिका',
      'रोहिणी',
      'मृगशिरा',
      'आर्द्रा',
      'पुनर्वसु',
      'पुष्य',
      'आश्लेषा',
      'मघा',
      'पूर्वा फाल्गुनी',
      'उत्तरा फाल्गुनी',
      'हस्त',
      'चित्रा',
      'स्वाति',
      'विशाखा',
      'अनुराधा',
      'ज्येष्ठा',
      'मूल',
      'पूर्वाषाढ़ा',
      'उत्तराषाढ़ा',
      'श्रवण',
      'धनिष्ठा',
      'शतभिषा',
      'पूर्वा भाद्रपद',
      'उत्तरा भाद्रपद',
      'रेवती',
    ];
    return switch (lang) {
      AppLanguage.en => en[nakshatraIndex],
      AppLanguage.gu => gu[nakshatraIndex],
      AppLanguage.hi => hi[nakshatraIndex],
    };
  }

  String pakshaLabel(AppLanguage lang) {
    return switch ((isSud, lang)) {
      (true, AppLanguage.en) => 'Sud',
      (false, AppLanguage.en) => 'Vad',
      (true, AppLanguage.gu) => 'સુદ',
      (false, AppLanguage.gu) => 'વદ',
      (true, AppLanguage.hi) => 'शुक्ल',
      (false, AppLanguage.hi) => 'कृष्ण',
    };
  }

  String tithiName(AppLanguage lang) {
    if (isPoonam) {
      return switch (lang) {
        AppLanguage.en => 'Poonam',
        AppLanguage.gu => 'પૂનમ',
        AppLanguage.hi => 'पूर्णिमा',
      };
    }
    if (isAmas) {
      return switch (lang) {
        AppLanguage.en => 'Amas',
        AppLanguage.gu => 'અમાસ',
        AppLanguage.hi => 'अमावस्या',
      };
    }
    const en = [
      '',
      'Ekam',
      'Bij',
      'Trij',
      'Choth',
      'Pancham',
      'Chhath',
      'Satam',
      'Atham',
      'Nom',
      'Dasham',
      'Agiyaras',
      'Baras',
      'Teras',
      'Chaudash',
    ];
    const gu = [
      '',
      'એકમ',
      'બીજ',
      'ત્રીજ',
      'ચોથ',
      'પાંચમ',
      'છઠ્ઠ',
      'સાતમ',
      'આઠમ',
      'નોમ',
      'દશમ',
      'અગિયારસ',
      'બારસ',
      'તેરસ',
      'ચૌદશ',
    ];
    const hi = [
      '',
      'प्रतिपदा',
      'द्वितीया',
      'तृतीया',
      'चतुर्थी',
      'पंचमी',
      'षष्ठी',
      'सप्तमी',
      'अष्टमी',
      'नवमी',
      'दशमी',
      'एकादशी',
      'द्वादशी',
      'त्रयोदशी',
      'चतुर्दशी',
    ];
    return switch (lang) {
      AppLanguage.en => en[pakshaDay],
      AppLanguage.gu => gu[pakshaDay],
      AppLanguage.hi => hi[pakshaDay],
    };
  }

  String shortCellLabel(AppLanguage lang) {
    if (isPoonam || isAmas) return tithiName(lang);
    return '${pakshaLabel(lang)} $pakshaDay';
  }

  String monthName(AppLanguage lang) {
    const en = [
      'Kartak',
      'Magshar',
      'Posh',
      'Maha',
      'Fagan',
      'Chaitra',
      'Vaishakh',
      'Jeth',
      'Ashadh',
      'Shravan',
      'Bhadarvo',
      'Aso',
    ];
    const gu = [
      'કારતક',
      'માગશર',
      'પોષ',
      'મહા',
      'ફાગણ',
      'ચૈત્ર',
      'વૈશાખ',
      'જેઠ',
      'અષાઢ',
      'શ્રાવણ',
      'ભાદરવો',
      'આસો',
    ];
    const hi = [
      'कार्तिक',
      'मार्गशीर्ष',
      'पौष',
      'माघ',
      'फाल्गुन',
      'चैत्र',
      'वैशाख',
      'ज्येष्ठ',
      'आषाढ़',
      'श्रावण',
      'भाद्रपद',
      'आश्विन',
    ];
    return switch (lang) {
      AppLanguage.en => en[gujaratiMonthIndex],
      AppLanguage.gu => gu[gujaratiMonthIndex],
      AppLanguage.hi => hi[gujaratiMonthIndex],
    };
  }

  String? festivalName(AppLanguage lang) {
    final fixed = switch ((date.month, date.day)) {
      (1, 14) => (
        'Uttarayan / Makar Sankranti',
        'ઉત્તરાયણ / મકરસંક્રાંતિ',
        'उत्तरायण / मकर संक्रांति',
      ),
      (1, 26) => ('Republic Day', 'પ્રજાસત્તાક દિન', 'गणतंत्र दिवस'),
      (8, 15) => ('Independence Day', 'સ્વાતંત્ર્ય દિન', 'स्वतंत्रता दिवस'),
      (10, 2) => ('Gandhi Jayanti', 'ગાંધી જયંતિ', 'गांधी जयंती'),
      (12, 25) => ('Christmas', 'નાતાલ', 'क्रिसमस'),
      _ => null,
    };

    final tithiFest = switch ((gujaratiMonthIndex, tithiNumber)) {
      (0, 1) => ('Gujarati New Year', 'બેસતું વર્ષ', 'गुजराती नव वर्ष'),
      (0, 2) => ('Bhai Bij', 'ભાઈબીજ', 'भाई दूज'),
      (0, 5) => ('Labh Pancham', 'લાભ પાંચમ', 'लाभ पंचमी'),
      (0, 11) => ('Dev Uthi Ekadashi', 'દેવઊઠી અગિયારસ', 'देवउठनी एकादशी'),
      (0, 15) => ('Dev Diwali', 'દેવ દિવાળી', 'देव दीपावली'),
      (3, 5) => ('Vasant Panchami', 'વસંત પંચમી', 'वसंत पंचमी'),
      (3, 29) => ('Maha Shivratri', 'મહાશિવરાત્રી', 'महाशिवरात्रि'),
      (4, 15) => ('Holi', 'હોળી', 'होली'),
      (4, 16) => ('Dhuleti', 'ધૂળેટી', 'धुलेंडी'),
      (5, 1) => ('Chaitra Navratri', 'ચૈત્રી નવરાત્રી', 'चैत्र नवरात्रि'),
      (5, 9) => ('Ram Navami', 'રામ નવમી', 'राम नवमी'),
      (5, 15) => ('Hanuman Jayanti', 'હનુમાન જયંતિ', 'हनुमान जयंती'),
      (6, 3) => ('Akha Trij', 'અખાત્રીજ', 'अक्षय तृतीया'),
      (8, 2) => ('Rath Yatra', 'રથયાત્રા', 'रथ यात्रा'),
      (8, 11) => ('Devshayani Ekadashi', 'દેવશયની અગિયારસ', 'देवशयनी एकादशी'),
      (8, 15) => ('Guru Purnima', 'ગુરુ પૂર્ણિમા', 'गुरु पूर्णिमा'),
      (9, 15) => ('Raksha Bandhan', 'રક્ષાબંધન', 'रक्षाबंधन'),
      (9, 23) => ('Janmashtami', 'જન્માષ્ટમી', 'जन्माष्टमी'),
      (10, 4) => ('Ganesh Chaturthi', 'ગણેશ ચતુર્થી', 'गणेश चतुर्थी'),
      (10, 14) => ('Anant Chaturdashi', 'અનંત ચૌદશ', 'अनंत चतुर्दशी'),
      (11, 1) => ('Navratri Begins', 'નવરાત્રી પ્રારંભ', 'नवरात्रि प्रारंभ'),
      (11, 8) => ('Durga Ashtami', 'દુર્ગાષ્ટમી', 'दुर्गाष्टमी'),
      (11, 10) => ('Dussehra', 'દશેરા', 'दशहरा'),
      (11, 15) => ('Sharad Purnima', 'શરદ પૂનમ', 'शरद पूर्णिमा'),
      (11, 28) => ('Dhanteras', 'ધનતેરસ', 'धनतेरस'),
      (11, 29) => ('Kali Chaudash', 'કાળી ચૌદશ', 'काली चौदस'),
      (11, 30) => ('Diwali', 'દિવાળી', 'दीपावली'),
      _ => null,
    };

    final names = <String>[];
    if (tithiFest != null) {
      names.add(switch (lang) {
        AppLanguage.en => tithiFest.$1,
        AppLanguage.gu => tithiFest.$2,
        AppLanguage.hi => tithiFest.$3,
      });
    }
    if (fixed != null) {
      names.add(switch (lang) {
        AppLanguage.en => fixed.$1,
        AppLanguage.gu => fixed.$2,
        AppLanguage.hi => fixed.$3,
      });
    }
    return names.isEmpty ? null : names.join(' • ');
  }
}

class PanchangCalculator {
  static double _norm(double deg) {
    final r = deg % 360.0;
    return r < 0 ? r + 360.0 : r;
  }

  static double _toRad(double deg) => deg * pi / 180.0;

  static double _julianDay(DateTime utc) {
    int y = utc.year;
    int m = utc.month;
    final d =
        utc.day + (utc.hour + utc.minute / 60.0 + utc.second / 3600.0) / 24.0;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        d +
        b -
        1524.5;
  }

  static (double sunLon, double moonLon) _sunMoonLongitudes(DateTime utc) {
    final d = _julianDay(utc) - 2451545.0;

    final lSun = _norm(280.460 + 0.9856474 * d);
    final gSun = _norm(357.528 + 0.9856003 * d);
    final sunLon = _norm(
      lSun + 1.915 * sin(_toRad(gSun)) + 0.020 * sin(_toRad(2 * gSun)),
    );

    final lMoon = _norm(218.316 + 13.176396 * d);
    final mMoon = _norm(134.963 + 13.064993 * d);
    final elongation = _norm(lMoon - lSun);
    final moonLon = _norm(
      lMoon +
          6.289 * sin(_toRad(mMoon)) -
          1.274 * sin(_toRad(mMoon - 2 * elongation)) +
          0.658 * sin(_toRad(2 * elongation)),
    );

    return (sunLon, moonLon);
  }

  static TithiInfo calculate(DateTime date) {
    final sunriseApproxUtc = DateTime(
      date.year,
      date.month,
      date.day,
      6,
      30,
    ).toUtc();
    final (sunLon, moonLon) = _sunMoonLongitudes(sunriseApproxUtc);

    final diff = _norm(moonLon - sunLon);
    final tithiNumber = (diff / 12.0).floor() + 1;
    final isSud = tithiNumber <= 15;
    final pakshaDay = isSud ? tithiNumber : tithiNumber - 15;

    // Sidereal Moon for Rashi, Nakshatra, Panchak & Vinchhudo
    final siderealMoon = _norm(moonLon - 24.0);
    final rashiIndex = (siderealMoon / 30.0).floor() % 12;
    final nakshatraIndex = (siderealMoon / (360.0 / 27.0)).floor() % 27;
    final isPanchak = siderealMoon >= 293.333; // Dhanishta 3rd pada to Revati
    final isVinchhudo =
        siderealMoon >= 210.0 && siderealMoon < 240.0; // Vrishchik

    final approxNewMoonUtc = sunriseApproxUtc.subtract(
      Duration(hours: ((tithiNumber - 1) * 23.6).round()),
    );
    final (nmSunLon, _) = _sunMoonLongitudes(approxNewMoonUtc);
    final siderealSun = _norm(nmSunLon - 24.0);
    final sunRashi = (siderealSun / 30.0).floor();
    final gujaratiMonthIndex = (sunRashi - 6 + 12) % 12;

    final vikramSamvat = (date.month >= 10 && gujaratiMonthIndex <= 2)
        ? date.year + 57
        : date.year + 56;

    return TithiInfo(
      date: DateTime(date.year, date.month, date.day),
      tithiNumber: tithiNumber,
      isSud: isSud,
      pakshaDay: pakshaDay,
      gujaratiMonthIndex: gujaratiMonthIndex,
      vikramSamvat: vikramSamvat,
      rashiIndex: rashiIndex,
      nakshatraIndex: nakshatraIndex,
      isPanchak: isPanchak,
      isVinchhudo: isVinchhudo,
    );
  }

  /// Scans the next [daysAhead] days and returns upcoming festivals.
  static List<FestivalItem> getUpcomingFestivals(
    DateTime fromDate,
    AppLanguage lang, {
    int daysAhead = 180,
  }) {
    final results = <FestivalItem>[];
    final seenNames = <String>{};
    final start = DateTime(fromDate.year, fromDate.month, fromDate.day);

    for (int i = 0; i < daysAhead; i++) {
      final d = start.add(Duration(days: i));
      final info = calculate(d);
      final fest = info.festivalName(lang);
      if (fest != null && !seenNames.contains(fest)) {
        seenNames.add(fest);
        results.add(
          FestivalItem(
            date: d,
            name: fest,
            tithiLabel:
                '${info.monthName(lang)} ${info.pakshaLabel(lang)} ${info.tithiName(lang)}',
          ),
        );
      }
    }
    return results;
  }
}
