import 'package:flutter/material.dart';
import '../utils/sun_calculator.dart';

enum ChoghadiyaQuality { auspicious, neutral, inauspicious }

class TimeWindow {
  final DateTime startTime;
  final DateTime endTime;

  const TimeWindow({required this.startTime, required this.endTime});

  bool isActiveAt(DateTime time) {
    return !time.isBefore(startTime) && time.isBefore(endTime);
  }
}

class ChoghadiyaSlot {
  final String name;
  final String subtitle;
  final ChoghadiyaQuality quality;
  final DateTime startTime;
  final DateTime endTime;
  final bool isDay;

  ChoghadiyaSlot({
    required this.name,
    required this.subtitle,
    required this.quality,
    required this.startTime,
    required this.endTime,
    required this.isDay,
  });

  bool isActiveAt(DateTime time) {
    return !time.isBefore(startTime) && time.isBefore(endTime);
  }

  double progressAt(DateTime time) {
    final total = endTime.difference(startTime).inMilliseconds;
    if (total <= 0) return 0.0;
    final elapsed = time.difference(startTime).inMilliseconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  Color get color {
    switch (quality) {
      case ChoghadiyaQuality.auspicious:
        return const Color(0xFF1B8A5A);
      case ChoghadiyaQuality.neutral:
        return const Color(0xFFD97706);
      case ChoghadiyaQuality.inauspicious:
        return const Color(0xFFDC2626);
    }
  }
}

class ChoghadiyaDayData {
  final DateTime vedicDate;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime nextSunrise;
  final List<ChoghadiyaSlot> daySlots;
  final List<ChoghadiyaSlot> nightSlots;
  final TimeWindow rahuKaal;
  final TimeWindow abhijitMuhurat;

  ChoghadiyaDayData({
    required this.vedicDate,
    required this.sunrise,
    required this.sunset,
    required this.nextSunrise,
    required this.daySlots,
    required this.nightSlots,
    required this.rahuKaal,
    required this.abhijitMuhurat,
  });

  ChoghadiyaSlot? getActiveSlot(DateTime now) {
    for (final slot in [...daySlots, ...nightSlots]) {
      if (slot.isActiveAt(now)) return slot;
    }
    return null;
  }
}

class ChoghadiyaEngine {
  static const Map<String, (String, ChoghadiyaQuality)> _meta = {
    'Amrit': ('Best for all auspicious work', ChoghadiyaQuality.auspicious),
    'Shubh': ('Good for ceremonies & new starts', ChoghadiyaQuality.auspicious),
    'Labh': (
      'Ideal for business & financial gain',
      ChoghadiyaQuality.auspicious,
    ),
    'Chal': ('Good for travel & movement', ChoghadiyaQuality.neutral),
    'Udveg': (
      'Avoid major decisions; stressful',
      ChoghadiyaQuality.inauspicious,
    ),
    'Kaal': ('Avoid new ventures; unfavorable', ChoghadiyaQuality.inauspicious),
    'Rog': (
      'Avoid health or major commitments',
      ChoghadiyaQuality.inauspicious,
    ),
  };

  // DateTime.weekday: 1 = Monday ... 7 = Sunday
  static const Map<int, List<String>> _daySequences = {
    7: ['Udveg', 'Chal', 'Labh', 'Amrit', 'Kaal', 'Shubh', 'Rog', 'Udveg'],
    1: ['Amrit', 'Kaal', 'Shubh', 'Rog', 'Udveg', 'Chal', 'Labh', 'Amrit'],
    2: ['Rog', 'Udveg', 'Chal', 'Labh', 'Amrit', 'Kaal', 'Shubh', 'Rog'],
    3: ['Labh', 'Amrit', 'Kaal', 'Shubh', 'Rog', 'Udveg', 'Chal', 'Labh'],
    4: ['Shubh', 'Rog', 'Udveg', 'Chal', 'Labh', 'Amrit', 'Kaal', 'Shubh'],
    5: ['Chal', 'Labh', 'Amrit', 'Kaal', 'Shubh', 'Rog', 'Udveg', 'Chal'],
    6: ['Kaal', 'Shubh', 'Rog', 'Udveg', 'Chal', 'Labh', 'Amrit', 'Kaal'],
  };

  static const Map<int, List<String>> _nightSequences = {
    7: ['Shubh', 'Amrit', 'Chal', 'Rog', 'Kaal', 'Labh', 'Udveg', 'Shubh'],
    1: ['Chal', 'Rog', 'Kaal', 'Labh', 'Udveg', 'Shubh', 'Amrit', 'Chal'],
    2: ['Kaal', 'Labh', 'Udveg', 'Shubh', 'Amrit', 'Chal', 'Rog', 'Kaal'],
    3: ['Udveg', 'Shubh', 'Amrit', 'Chal', 'Rog', 'Kaal', 'Labh', 'Udveg'],
    4: ['Amrit', 'Chal', 'Rog', 'Kaal', 'Labh', 'Udveg', 'Shubh', 'Amrit'],
    5: ['Rog', 'Kaal', 'Labh', 'Udveg', 'Shubh', 'Amrit', 'Chal', 'Rog'],
    6: ['Labh', 'Udveg', 'Shubh', 'Amrit', 'Chal', 'Rog', 'Kaal', 'Labh'],
  };

  // 0-based index of the 8 daytime segments for Rahu Kaal
  static const Map<int, int> _rahuKaalIndex = {
    1: 1, // Monday: 2nd segment
    2: 6, // Tuesday: 7th segment
    3: 4, // Wednesday: 5th segment
    4: 5, // Thursday: 6th segment
    5: 3, // Friday: 4th segment
    6: 2, // Saturday: 3rd segment
    7: 7, // Sunday: 8th segment
  };

  static ChoghadiyaDayData generate({
    required DateTime referenceTime,
    required double latitude,
    required double longitude,
    bool respectVedicMidnight = true,
  }) {
    DateTime targetDate = DateTime(
      referenceTime.year,
      referenceTime.month,
      referenceTime.day,
    );
    SunTimes sun = SunCalculator.calculate(targetDate, latitude, longitude);

    if (respectVedicMidnight && referenceTime.isBefore(sun.sunrise)) {
      targetDate = targetDate.subtract(const Duration(days: 1));
      sun = SunCalculator.calculate(targetDate, latitude, longitude);
    }

    final nextDate = targetDate.add(const Duration(days: 1));
    final nextSun = SunCalculator.calculate(nextDate, latitude, longitude);

    final totalDayMs = sun.sunset.difference(sun.sunrise).inMilliseconds;
    final dayDurationMs = totalDayMs / 8.0;
    final nightDurationMs =
        nextSun.sunrise.difference(sun.sunset).inMilliseconds / 8.0;

    final dayNames = _daySequences[targetDate.weekday]!;
    final nightNames = _nightSequences[targetDate.weekday]!;

    final daySlots = List.generate(8, (i) {
      final name = dayNames[i];
      final (subtitle, quality) = _meta[name]!;
      return ChoghadiyaSlot(
        name: name,
        subtitle: subtitle,
        quality: quality,
        startTime: sun.sunrise.add(
          Duration(milliseconds: (dayDurationMs * i).round()),
        ),
        endTime: sun.sunrise.add(
          Duration(milliseconds: (dayDurationMs * (i + 1)).round()),
        ),
        isDay: true,
      );
    });

    final nightSlots = List.generate(8, (i) {
      final name = nightNames[i];
      final (subtitle, quality) = _meta[name]!;
      return ChoghadiyaSlot(
        name: name,
        subtitle: subtitle,
        quality: quality,
        startTime: sun.sunset.add(
          Duration(milliseconds: (nightDurationMs * i).round()),
        ),
        endTime: sun.sunset.add(
          Duration(milliseconds: (nightDurationMs * (i + 1)).round()),
        ),
        isDay: false,
      );
    });

    // Rahu Kaal (1/8th of daytime)
    final rahuIdx = _rahuKaalIndex[targetDate.weekday]!;
    final rahuKaal = TimeWindow(
      startTime: daySlots[rahuIdx].startTime,
      endTime: daySlots[rahuIdx].endTime,
    );

    // Abhijit Muhurat (8th of 15 daytime Muhurtas, centered at solar noon)
    final muhurtaMs = totalDayMs / 15.0;
    final abhijitMuhurat = TimeWindow(
      startTime: sun.sunrise.add(
        Duration(milliseconds: (muhurtaMs * 7).round()),
      ),
      endTime: sun.sunrise.add(Duration(milliseconds: (muhurtaMs * 8).round())),
    );

    return ChoghadiyaDayData(
      vedicDate: targetDate,
      sunrise: sun.sunrise,
      sunset: sun.sunset,
      nextSunrise: nextSun.sunrise,
      daySlots: daySlots,
      nightSlots: nightSlots,
      rahuKaal: rahuKaal,
      abhijitMuhurat: abhijitMuhurat,
    );
  }
}
