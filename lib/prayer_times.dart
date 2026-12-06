import 'dart:math' as math;

import 'package:timezone/timezone.dart' as tz;

/// طريقة حساب مواقيت الصلاة.
enum CalcMethod {
  egyptian('الهيئة المصرية العامة للمساحة', 19.5, 17.5),
  muslimWorldLeague('رابطة العالم الإسلامي', 18.0, 17.0),
  ummAlQura('أم القرى', 18.5, 18.0);

  const CalcMethod(this.label, this.fajrAngle, this.ishaAngle);

  final String label;
  final double fajrAngle;
  final double ishaAngle;
}

/// فجر وعصر يوم واحد بتوقيت المدينة المختارة.
class DayPrayerTimes {
  const DayPrayerTimes({required this.fajr, required this.asr});

  final tz.TZDateTime fajr;
  final tz.TZDateTime asr;
}

/// فجر وعصر يوم واحد بالساعات المحلية (٠ إلى ٢٤) قبل تحويلها إلى لحظة مطلقة.
class PrayerHours {
  const PrayerHours({required this.fajr, required this.asr});

  final double fajr;
  final double asr;

  bool get isValid => fajr.isFinite && asr.isFinite && fajr > 0 && asr < 24;
}

double _dtr(double degrees) => degrees * math.pi / 180;
double _rtd(double radians) => radians * 180 / math.pi;

double _julianDay(int year, int month, int day) {
  int y = year;
  int m = month;
  if (m <= 2) {
    y -= 1;
    m += 12;
  }
  final int a = (y / 100).floor();
  final int b = 2 - a + (a / 4).floor();
  return (365.25 * (y + 4716)).floor() +
      (30.6001 * (m + 1)).floor() +
      day +
      b -
      1524.5;
}

/// مواقيت الفجر والعصر ليوم محلي، بالساعات، دون أي شبكة.
/// [tzHours] فرق التوقيت المحلي عن UTC في ذلك اليوم (مثلًا 2 لمصر).
PrayerHours computePrayerHours({
  required DateTime localDate,
  required double latitude,
  required double longitude,
  required double tzHours,
  CalcMethod method = CalcMethod.egyptian,
}) {
  final double jd =
      _julianDay(localDate.year, localDate.month, localDate.day) - longitude / (15 * 24);
  final double t = (jd - 2451545.0) / 36525;

  final double l0 = (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360;
  final double m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
  final double c = math.sin(_dtr(m)) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
      math.sin(_dtr(2 * m)) * (0.019993 - 0.000101 * t) +
      math.sin(_dtr(3 * m)) * 0.000289;
  final double omega = 125.04 - 1934.136 * t;
  final double lambda = l0 + c - 0.00569 - 0.00478 * math.sin(_dtr(omega));
  final double eps0 =
      23 + (26 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60) / 60;
  final double eps = eps0 + 0.00256 * math.cos(_dtr(omega));
  final double declination =
      _rtd(math.asin(math.sin(_dtr(eps)) * math.sin(_dtr(lambda))));

  final double y = math.pow(math.tan(_dtr(eps / 2)), 2).toDouble();
  final double ecc = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
  final double eqTime = 4 *
      _rtd(y * math.sin(2 * _dtr(l0)) -
          2 * ecc * math.sin(_dtr(m)) +
          4 * ecc * y * math.sin(_dtr(m)) * math.cos(2 * _dtr(l0)) -
          0.5 * y * y * math.sin(4 * _dtr(l0)) -
          1.25 * ecc * ecc * math.sin(2 * _dtr(m)));

  final double dhuhr = 12 + tzHours - longitude / 15 - eqTime / 60;

  double hourAngle(double altitude) {
    final double cosH = (math.sin(_dtr(altitude)) -
            math.sin(_dtr(latitude)) * math.sin(_dtr(declination))) /
        (math.cos(_dtr(latitude)) * math.cos(_dtr(declination)));
    final double clamped = cosH.clamp(-1.0, 1.0);
    return _rtd(math.acos(clamped)) / 15.0;
  }

  final double fajrHour = dhuhr - hourAngle(-method.fajrAngle);
  final double asrAltitude =
      _rtd(math.atan(1 / (1 + math.tan(_dtr((latitude - declination).abs())))));
  final double asrHour = dhuhr + hourAngle(asrAltitude);

  return PrayerHours(fajr: fajrHour, asr: asrHour);
}

/// مواقيت الفجر والعصر ليوم واحد في مدينة، كلحظات مطلقة على ساعتها المحلية.
///
/// [location] منطقة المدينة الزمنية، و[date] يومها المحلي (يُستخدم اليوم والشهر
/// والسنة فقط). الحساب بالساعات المحلية ثم يُبنى بالتوقيت المحلي للمدينة، فيخرج
/// الوقت صحيحًا حتى لو كان هاتف القارئ في منطقة زمنية أخرى.
DayPrayerTimes computeDayPrayerTimes({
  required tz.Location location,
  required DateTime date,
  required double latitude,
  required double longitude,
  CalcMethod method = CalcMethod.egyptian,
}) {
  final tz.TZDateTime noon = tz.TZDateTime(location, date.year, date.month, date.day, 12);
  final double tzHours = noon.timeZoneOffset.inMinutes / 60.0;
  final PrayerHours hours = computePrayerHours(
    localDate: noon,
    latitude: latitude,
    longitude: longitude,
    tzHours: tzHours,
    method: method,
  );
  tz.TZDateTime at(double hour) {
    final int totalMinutes = (hour * 60).round();
    // نبني الوقت بساعة المدينة نفسها لا بإضافة مدة مطلقة، حتى يصحّ اليوم الذي
    // يتغير فيه التوقيت الصيفي.
    return tz.TZDateTime(
      location,
      noon.year,
      noon.month,
      noon.day,
      totalMinutes ~/ 60,
      totalMinutes % 60,
    );
  }

  return DayPrayerTimes(fajr: at(hours.fajr), asr: at(hours.asr));
}
