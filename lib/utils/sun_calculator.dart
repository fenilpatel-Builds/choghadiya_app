import 'dart:math';

class SunTimes {
  final DateTime sunrise;
  final DateTime sunset;

  SunTimes({required this.sunrise, required this.sunset});
}

class SunCalculator {
  /// Calculates local Sunrise and Sunset for a given [date], [latitude], and [longitude].
  static SunTimes calculate(DateTime date, double latitude, double longitude) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;

    // Fractional year in radians
    final gamma = (2 * pi / 365) * (dayOfYear - 1);

    // Equation of time (minutes)
    final eqTime =
        229.18 *
        (0.000075 +
            0.001868 * cos(gamma) -
            0.032077 * sin(gamma) -
            0.014615 * cos(2 * gamma) -
            0.040849 * sin(2 * gamma));

    // Solar declination angle (radians)
    final decl =
        0.006918 -
        0.399912 * cos(gamma) +
        0.070257 * sin(gamma) -
        0.006758 * cos(2 * gamma) +
        0.000907 * sin(2 * gamma) -
        0.002697 * cos(3 * gamma) +
        0.00148 * sin(3 * gamma);

    final latRad = latitude * pi / 180.0;
    const zenithRad = 90.833 * pi / 180.0;

    final cosHa =
        (cos(zenithRad) / (cos(latRad) * cos(decl))) -
        (tan(latRad) * tan(decl));

    // Clamp to avoid NaN near polar regions
    final clampedCosHa = cosHa.clamp(-1.0, 1.0);
    final haDeg = acos(clampedCosHa) * 180.0 / pi;

    final sunriseMinutesUtc = 720 - 4 * (longitude + haDeg) - eqTime;
    final sunsetMinutesUtc = 720 - 4 * (longitude - haDeg) - eqTime;

    final baseUtc = DateTime.utc(date.year, date.month, date.day);

    final sunrise = baseUtc
        .add(Duration(seconds: (sunriseMinutesUtc * 60).round()))
        .toLocal();
    final sunset = baseUtc
        .add(Duration(seconds: (sunsetMinutesUtc * 60).round()))
        .toLocal();

    return SunTimes(sunrise: sunrise, sunset: sunset);
  }
}
