import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class TripsModel extends ChangeNotifier {
  TripsModel(this._repo);

  final TripRepository _repo;

  List<Trip> items = const [];
  ApiException? error;
  bool loading = false;

  int _request = 0;
  bool _disposed = false;

  Future<void> load() async {
    final id = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final r = await _repo.getAll();
      if (id == _request) items = r;
    } on ApiException catch (e) {
      if (id == _request) error = e;
    } finally {
      if (id == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<Trip> save(Trip trip) async {
    final isNew = trip.id.isEmpty;
    final saved = isNew ? await _repo.create(trip) : await _repo.update(trip);
    items = isNew
        ? [saved, ...items]
        : [for (final t in items) t.id == saved.id ? saved : t];
    notifyListeners();
    return saved;
  }

  Future<void> remove(Trip trip) async {
    await _repo.delete(trip.id);
    items = [
      for (final t in items)
        if (t.id != trip.id) t,
    ];
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
