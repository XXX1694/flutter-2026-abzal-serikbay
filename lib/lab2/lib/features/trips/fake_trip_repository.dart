import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({
    this.fail = false,
    this.delay = Duration.zero,
    bool seed = true,
  }) {
    if (seed) _items.addAll(_seeded());
  }

  bool fail;
  final Duration delay;
  final List<Trip> _items = [];
  int _next = 3;

  static List<Trip> _seeded() => [
    Trip(
      id: '1',
      country: 'Japan',
      startDate: DateTime(2027, 4, 1),
      endDate: DateTime(2027, 4, 12),
      budget: 3200,
      notes: 'Cherry blossoms',
      rating: 5,
    ),
    Trip(
      id: '2',
      country: 'Italy',
      startDate: DateTime(2024, 6, 10),
      endDate: DateTime(2024, 6, 20),
      budget: 1800,
      rating: 4,
    ),
  ];

  Future<void> _gate() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<Trip>> getAll() async {
    await _gate();
    return List.of(_items);
  }

  @override
  Future<Trip> getById(String id) async {
    await _gate();
    return _items.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<Trip> create(Trip draft) async {
    await _gate();
    final created = draft.copyWith(id: '${_next++}');
    _items.add(created);
    return created;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _gate();
    final i = _items.indexWhere((t) => t.id == trip.id);
    if (i < 0) throw const NotFoundException();
    _items[i] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _gate();
    if (!_items.any((t) => t.id == id)) throw const NotFoundException();
    _items.removeWhere((t) => t.id == id);
  }
}
