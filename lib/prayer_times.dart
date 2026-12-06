import 'dart:math' as math;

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

/// مدينة يختارها القارئ لحساب المواقيت دون أي إذن موقع.
enum AzkarCity {
  suez('السويس', 29.9668, 32.5498),
  cairo('القاهرة', 30.0444, 31.2357),
  giza('الجيزة', 30.0131, 31.2089),
  alexandria('الإسكندرية', 31.2001, 29.9187),
  mansoura('المنصورة', 31.0409, 31.3785),
  asyut('أسيوط', 27.1809, 31.1837);

  const AzkarCity(this.label, this.latitude, this.longitude);

  final String label;
  final double latitude;
  final double longitude;
}

/// فجر وعصر يوم واحد بالتوقيت المحلي للجهاز.
class DayPrayerTimes {
  const DayPrayerTimes({required this.fajr, required this.asr});

  final DateTime fajr;
  final DateTime asr;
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

/// مواقيت الفجر والعصر ليوم محلي واحد، محسوبة على الجهاز بلا شبكة.
DayPrayerTimes computeDayPrayerTimes({
  required DateTime date,
  required double latitude,
  required double longitude,
  CalcMethod method = CalcMethod.egyptian,
}) {
  final DateTime localDay = DateTime(date.year, date.month, date.day);
  final double tz = localDay.timeZoneOffset.inMinutes / 60.0;
  final double jd = _julianDay(localDay.year, localDay.month, localDay.day) - longitude / (15 * 24);
  final double t = (jd - 2451545.0) / 36525;

  final double l0 = (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360;
  final double m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
  final double c = math.sin(_dtr(m)) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
      math.sin(_dtr(2 * m)) * (0.019993 - 0.000101 * t) +
      math.sin(_dtr(3 * m)) * 0.000289;
  final double omega = 125.04 - 1934.136 * t;
  final double lambda = l0 + c - 0.00569 - 0.00478 * math.sin(_dtr(omega));
  final double eps0 = 23 + (26 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60) / 60;
  final double eps = eps0 + 0.00256 * math.cos(_dtr(omega));
  final double declination = _rtd(math.asin(math.sin(_dtr(eps)) * math.sin(_dtr(lambda))));

  final double y = math.pow(math.tan(_dtr(eps / 2)), 2).toDouble();
  final double ecc = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
  final double eqTime = 4 *
      _rtd(y * math.sin(2 * _dtr(l0)) -
          2 * ecc * math.sin(_dtr(m)) +
          4 * ecc * y * math.sin(_dtr(m)) * math.cos(2 * _dtr(l0)) -
          0.5 * y * y * math.sin(4 * _dtr(l0)) -
          1.25 * ecc * ecc * math.sin(2 * _dtr(m)));

  final double dhuhr = 12 + tz - longitude / 15 - eqTime / 60;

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

  DateTime toLocal(double hours) {
    final int totalMinutes = (hours * 60).round();
    return DateTime(localDay.year, localDay.month, localDay.day)
        .add(Duration(minutes: totalMinutes));
  }

  return DayPrayerTimes(fajr: toLocal(fajrHour), asr: toLocal(asrHour));
}
