import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import 'user_test.dart';

class _NoToken extends SecureStore {
  const _NoToken();
  @override
  Future<String?> readToken() async => null;
}

HttpUserRepository repo(MockClientHandler handler) => HttpUserRepository(
  ApiClient(MockClient(handler), const _NoToken()),
  UsersCache(),
);

void main() {
  test('404 becomes NotFoundException', () {
    final r = repo((_) async => http.Response('{"error":"gone"}', 404));
    expect(r.getById(99), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException', () {
    final r = repo((_) async => http.Response('oops', 500));
    expect(r.getById(1), throwsA(isA<ServerException>()));
  });

  test('SocketException becomes NoConnectionException', () {
    final r = repo((_) async => throw const SocketException('down'));
    expect(r.getById(1), throwsA(isA<NoConnectionException>()));
  });

  test('lat as a number becomes BadResponseException', () {
    final json = userJson();
    (json['address'] as Map)['geo'] = {'lat': -37.3159, 'lng': '81.1496'};
    final r = repo((_) async => http.Response(jsonEncode(json), 200));
    expect(r.getById(1), throwsA(isA<BadResponseException>()));
  });
}
