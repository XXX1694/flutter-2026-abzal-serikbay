import 'package:travel_planner/core/storage/secure_store.dart';

class MemoryStore extends SecureStore {
  MemoryStore([this.token]);

  String? token;

  @override
  Future<void> saveToken(String token) async => this.token = token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}
