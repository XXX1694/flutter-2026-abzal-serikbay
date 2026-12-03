import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';

import '../../fakes/memory_store.dart';

final uri = Uri.https('example.com', '/x');

ApiClient client(MockClientHandler h, {String? token, bool withToken = true}) =>
    ApiClient(
      MockClient(h),
      MemoryStore(token),
      host: 'example.com',
      withToken: withToken,
      timeout: const Duration(milliseconds: 50),
    );

void main() {
  test('404 becomes NotFoundException', () {
    final c = client((_) async => http.Response('{}', 404));
    expect(c.get(uri), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException with the status', () {
    final c = client((_) async => http.Response('oops', 503));
    expect(
      c.get(uri),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 503)),
    );
  });

  test('422 becomes ClientErrorException', () {
    final c = client((_) async => http.Response('{}', 422));
    expect(c.get(uri), throwsA(isA<ClientErrorException>()));
  });

  test('SocketException becomes NoConnectionException', () {
    final c = client((_) async => throw const SocketException('down'));
    expect(c.get(uri), throwsA(isA<NoConnectionException>()));
  });

  test('a request that never answers becomes NoConnectionException', () {
    final never = Completer<http.Response>();
    final c = client((_) => never.future);
    expect(c.get(uri), throwsA(isA<NoConnectionException>()));
  });

  test('invalid JSON becomes BadResponseException', () {
    final c = client((_) async => http.Response('<html>', 200));
    expect(c.get(uri), throwsA(isA<BadResponseException>()));
  });

  test('POST answered with 200 instead of 201 is a BadResponse', () {
    final c = client((_) async => http.Response('{}', 200));
    expect(c.post(uri, {}), throwsA(isA<BadResponseException>()));
  });

  test(
    'the token is added from the store, unless withToken is false',
    () async {
      String? seen;
      final c = client((r) async {
        seen = r.headers['Authorization'];
        return http.Response('{}', 200);
      }, token: 'abc');
      await c.get(uri);
      expect(seen, 'Bearer abc');
      final open = client(
        (r) async {
          seen = r.headers['Authorization'];
          return http.Response('{}', 200);
        },
        token: 'abc',
        withToken: false,
      );
      await open.get(uri);
      expect(seen, isNull);
    },
  );
}
