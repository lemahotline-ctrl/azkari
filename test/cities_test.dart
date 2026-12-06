import 'package:azkari/cities.dart';
import 'package:azkari/prayer_times.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('every city loads its time zone and has sane coordinates', () {
    for (final AzkarCity city in allCities) {
      expect(tz.getLocation(city.timeZone).name, city.timeZone);
      expect(city.latitude.abs() <= 90, isTrue, reason: city.id);
      expect(city.longitude.abs() <= 180, isTrue, reason: city.id);
      expect(city.name.trim().isNotEmpty, isTrue, reason: city.id);
    }
  });

  test('all 27 governorates of Egypt are listed', () {
    expect(citiesOf(AzkarCountry.egypt).length, 27);
    expect(cityById('eg_aswan').name, 'أسوان');
  });

  test('ids are unique', () {
    final Set<String> ids = <String>{};
    for (final AzkarCity city in allCities) {
      expect(ids.add(city.id), isTrue, reason: 'duplicate id ${city.id}');
    }
  });

  test('search ignores hamza and ta marbuta', () {
    final AzkarCity alexandria = cityById('eg_alexandria');
    expect(cityMatches(alexandria, 'الاسكندريه'), isTrue);
    expect(cityMatches(alexandria, 'الإسكندرية'), isTrue);
    expect(cityMatches(alexandria, 'بغداد'), isFalse);
  });

  test('method follows the country', () {
    expect(cityById('eg_cairo').defaultMethod, CalcMethod.egyptian);
    expect(cityById('sa_riyadh').defaultMethod, CalcMethod.ummAlQura);
    expect(cityById('ae_dubai').defaultMethod, CalcMethod.ummAlQura);
    expect(cityById('jo_amman').defaultMethod, CalcMethod.muslimWorldLeague);
    expect(cityById('ma_casablanca').defaultMethod, CalcMethod.muslimWorldLeague);
  });

  test('Cairo times land on the right local clock', () {
    final DayPrayerTimes times = computeDayPrayerTimes(
      location: tz.getLocation('Africa/Cairo'),
      date: DateTime(2026, 12, 6),
      latitude: 30.0444,
      longitude: 31.2357,
    );
    expect('${times.fajr.hour}:${times.fajr.minute}', '5:5');
    expect('${times.asr.hour}:${times.asr.minute}', '14:36');
  });

  test('a city in another zone keeps its own wall clock', () {
    final DayPrayerTimes riyadh = computeDayPrayerTimes(
      location: tz.getLocation('Asia/Riyadh'),
      date: DateTime(2026, 12, 6),
      latitude: 24.7136,
      longitude: 46.6753,
      method: CalcMethod.ummAlQura,
    );
    expect(riyadh.fajr.location.name, 'Asia/Riyadh');
    expect(riyadh.fajr.hour, inInclusiveRange(4, 6));
  });
}
