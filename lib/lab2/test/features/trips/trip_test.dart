import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip.dart';

import '../../fakes/json_samples.dart';

void main() {
  test('fromJson parses the trip, the int budget becomes a double', () {
    final t = Trip.fromJson(tripJson());
    expect(t.country, 'Japan');
    expect(t.budget, 3200.0);
    expect(t.notes, isNull);
    expect(t.nights, 11);
  });

  test('fromJson with a string budget throws FormatException', () {
    final json = tripJson()..['budget'] = '3200';
    expect(() => Trip.fromJson(json), throwsFormatException);
  });

  test('toJson round-trips', () {
    final t = Trip.fromJson(tripJson());
    expect(Trip.fromJson(t.toJson()).toJson(), t.toJson());
  });

  test('statusAt follows the dates', () {
    final t = Trip.fromJson(tripJson());
    expect(t.statusAt(DateTime(2027, 1, 1)), TripStatus.upcoming);
    expect(t.statusAt(DateTime(2027, 4, 5)), TripStatus.ongoing);
    expect(t.statusAt(DateTime(2028, 1, 1)), TripStatus.past);
  });

  test('the end date must be after the start date', () {
    final start = DateTime(2027, 4, 10);
    expect(Trip.endError(start, DateTime(2027, 4, 9)), isNotNull);
    expect(Trip.endError(start, start), isNotNull);
    expect(Trip.endError(start, DateTime(2027, 4, 11)), isNull);
  });
}
