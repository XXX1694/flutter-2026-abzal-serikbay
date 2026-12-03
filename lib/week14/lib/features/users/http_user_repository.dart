import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final json = await _api.get(Uri.https(_api.host, '/users'));
    return _read('users', () {
      return [
        for (final u in json as List<dynamic>)
          User.fromJson(u as Map<String, dynamic>),
      ];
    });
  }

  @override
  Future<User> getById(int id) async {
    final json = await _api.get(Uri.https(_api.host, '/users/$id'));
    return _read('users/$id', () {
      return User.fromJson(json as Map<String, dynamic>);
    });
  }

  @override
  Future<User> create(User draft) async {
    final json = await _api.post(
      Uri.https(_api.host, '/users'),
      draft.toJson(),
    );
    return _read('users', () {
      return User.fromJson(json as Map<String, dynamic>);
    });
  }

  T _read<T>(String path, T Function() parse) {
    try {
      return parse();
    } on TypeError catch (e) {
      throw BadResponseException('$path: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$path: $e');
    }
  }
}
