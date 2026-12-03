import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

void main() {
  test('load fills items', () async {
    final m = TripsModel(FakeTripRepository());
    await m.load();
    expect(m.items.length, 2);
    expect(m.error, isNull);
  });

  test('load with no connection sets the error', () async {
    final m = TripsModel(FakeTripRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, false);
  });

  test('save of a new trip adds the server answer, with its id', () async {
    final m = TripsModel(FakeTripRepository());
    await m.load();
    final saved = await m.save(m.items.first.copyWith(id: '', country: 'Peru'));
    expect(saved.id, isNotEmpty);
    expect(m.items.first.country, 'Peru');
    expect(m.items.length, 3);
  });

  test('save of an existing trip replaces it', () async {
    final m = TripsModel(FakeTripRepository());
    await m.load();
    await m.save(m.items.first.copyWith(rating: 1));
    expect(m.items.length, 2);
    expect(m.items.first.rating, 1);
  });

  test('a failed delete keeps the item', () async {
    final repo = FakeTripRepository();
    final m = TripsModel(repo);
    await m.load();
    repo.fail = true;
    await expectLater(
      m.remove(m.items.first),
      throwsA(isA<NoConnectionException>()),
    );
    expect(m.items.length, 2);
  });

  test('a successful delete removes the item', () async {
    final m = TripsModel(FakeTripRepository());
    await m.load();
    await m.remove(m.items.first);
    expect(m.items.length, 1);
  });
}
