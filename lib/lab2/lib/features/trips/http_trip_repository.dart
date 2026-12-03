import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  static const base = '/api/v1/trips';

  final ApiClient _api;

  Uri _uri([String? id]) =>
      Uri.https(_api.host, id == null ? base : '$base/$id');

  @override
  Future<List<Trip>> getAll() async {
    final json = await _api.get(_uri());
    return _read('trips', () {
      return [
        for (final t in json as List<dynamic>)
          Trip.fromJson(t as Map<String, dynamic>),
      ];
    });
  }

  @override
  Future<Trip> getById(String id) async {
    final json = await _api.get(_uri(id));
    return _read(
      'trips/$id',
      () => Trip.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<Trip> create(Trip draft) async {
    final body = draft.toJson()..remove('id');
    final json = await _api.post(_uri(), body);
    return _read('trips', () => Trip.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<Trip> update(Trip trip) async {
    final json = await _api.put(_uri(trip.id), trip.toJson());
    return _read(
      'trips/${trip.id}',
      () => Trip.fromJson(json as Map<String, dynamic>),
    );
  }

  @override
  Future<void> delete(String id) => _api.delete(_uri(id));

  T _read<T>(String path, T Function() parse) {
    try {
      return parse();
    } on TypeError catch (e) {
      throw BadResponseException('$path: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$path: ${e.message}');
    }
  }
}
