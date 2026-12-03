import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? token}) : _token = token;

  final SecureStore _store;
  String? _token;

  bool get signedIn => _token != null;

  Future<void> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (password == 'wrongpass') throw const UnauthorizedException();
    final t = 'tok_${email.hashCode}';
    await _store.saveToken(t);
    _token = t;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}
