import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/http_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';

import '../../fakes/json_samples.dart';
import '../../fakes/memory_store.dart';

HttpTripRepository repo(MockClientHandler h) => HttpTripRepository(
  ApiClient(MockClient(h), MemoryStore('t'), host: 'x.mockapi.io'),
);

void main() {
  final trip = Trip.fromJson(tripJson());

  test('create POSTs JSON without an id and expects 201', () async {
    late http.Request seen;
    final r = repo((req) async {
      seen = req;
      return http.Response(jsonEncode(tripJson()), 201);
    });
    final created = await r.create(trip);
    expect(seen.method, 'POST');
    expect(seen.url.path, '/api/v1/trips');
    expect(seen.headers['Content-Type'], contains('application/json'));
    expect(jsonDecode(seen.body), isNot(contains('id')));
    expect(created.id, '7');
  });

  test('update PUTs to the id', () async {
    late http.Request seen;
    final r = repo((req) async {
      seen = req;
      return http.Response(jsonEncode(tripJson()), 200);
    });
    await r.update(trip);
    expect(seen.method, 'PUT');
    expect(seen.url.path, '/api/v1/trips/7');
  });

  test('delete accepts 204', () async {
    final r = repo((req) async {
      expect(req.method, 'DELETE');
      return http.Response('', 204);
    });
    await r.delete('7');
  });

  test('404 becomes NotFoundException', () {
    final r = repo((_) async => http.Response('Not found', 404));
    expect(r.getById('9'), throwsA(isA<NotFoundException>()));
  });

  test('500 becomes ServerException', () {
    final r = repo((_) async => http.Response('oops', 500));
    expect(r.getAll(), throwsA(isA<ServerException>()));
  });

  test('SocketException becomes NoConnectionException', () {
    final r = repo((_) async => throw const SocketException('down'));
    expect(r.getAll(), throwsA(isA<NoConnectionException>()));
  });

  test(
    'a bad field becomes BadResponseException naming resource and field',
    () {
      final bad = tripJson()..['rating'] = 'five';
      final r = repo((_) async => http.Response(jsonEncode([bad]), 200));
      expect(
        r.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            allOf(contains('trips'), contains('rating')),
          ),
        ),
      );
    },
  );
}
