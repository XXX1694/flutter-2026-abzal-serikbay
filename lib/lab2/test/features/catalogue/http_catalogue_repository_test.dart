import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/countries_cache.dart';
import 'package:travel_planner/features/catalogue/http_catalogue_repository.dart';

import '../../fakes/json_samples.dart';
import '../../fakes/memory_store.dart';

HttpCatalogueRepository repo(MockClientHandler h, Directory dir) =>
    HttpCatalogueRepository(
      ApiClient(
        MockClient(h),
        MemoryStore(),
        host: 'restcountries.com',
        withToken: false,
      ),
      CountriesCache(directory: () async => dir),
    );

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('cache'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('search uses the API query and the fields parameter', () async {
    Uri? seen;
    final r = repo((req) async {
      seen = req.url;
      return jsonResponse([countryJson()]);
    }, dir);
    final result = await r.search(query: 'kaz akh');
    expect(seen?.path, '/v3.1/name/kaz%20akh');
    expect(seen?.queryParameters['fields'], HttpCatalogueRepository.fields);
    expect(result.items.single.name.common, 'Kazakhstan');
    expect(result.fromCache, false);
  });

  test('404 on a search is an empty list', () async {
    final r = repo((_) async => http.Response('{"status":404}', 404), dir);
    expect((await r.search(query: 'zzz')).items, isEmpty);
  });

  test('no connection returns the cached list with the flag', () async {
    var online = true;
    final r = repo((_) async {
      if (!online) throw const SocketException('down');
      return jsonResponse([countryJson()]);
    }, dir);
    await r.search(region: 'Asia');
    online = false;
    final result = await r.search(region: 'Asia');
    expect(result.fromCache, true);
    expect(result.items.length, 1);
  });

  test('no connection and no cache rethrows NoConnectionException', () {
    final r = repo((_) async => throw const SocketException('down'), dir);
    expect(r.search(), throwsA(isA<NoConnectionException>()));
  });

  test('a wrong type in the list becomes BadResponseException', () {
    final bad = countryJson()..['population'] = 'many';
    final r = repo((_) async => jsonResponse([bad]), dir);
    expect(
      r.search(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('countries'), contains('population')),
        ),
      ),
    );
  });
}
