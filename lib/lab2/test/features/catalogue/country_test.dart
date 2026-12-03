import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country.dart';

import '../../fakes/json_samples.dart';

void main() {
  test('fromJson parses the nested name and the languages', () {
    final c = Country.fromJson(countryJson());
    expect(c.name.official, 'Republic of Kazakhstan');
    expect(c.capital, 'Astana');
    expect(c.languages['kaz'], 'Kazakh');
    expect(c.populationLabel, '19.6 M');
  });

  test('fromJson with a string population throws FormatException', () {
    final json = countryJson()..['population'] = '19600000';
    expect(() => Country.fromJson(json), throwsFormatException);
  });

  test('a missing capital is null, not an error', () {
    final json = countryJson()..remove('capital');
    expect(Country.fromJson(json).capital, isNull);
  });

  test('toJson round-trips', () {
    final c = Country.fromJson(countryJson());
    final again = Country.fromJson(c.toJson());
    expect(again.toJson(), c.toJson());
  });
}
