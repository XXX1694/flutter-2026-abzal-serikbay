import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'countries_cache.dart';
import 'country.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this._api, this._cache);

  static const fields =
      'cca2,name,capital,region,population,flag,maps,languages';

  final ApiClient _api;
  final CountriesCache _cache;

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    try {
      final fresh = await _fetch(query, region);
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NotFoundException {
      return (items: const <Country>[], fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<Country>> _fetch(String query, String? region) async {
    final segments = query.isNotEmpty
        ? ['v3.1', 'name', query]
        : region != null
        ? ['v3.1', 'region', region]
        : ['v3.1', 'all'];
    final uri = Uri.https(_api.host, '/', {
      'fields': fields,
    }).replace(pathSegments: segments);
    final json = await _api.get(uri);
    try {
      return [
        for (final c in json as List<dynamic>)
          Country.fromJson(c as Map<String, dynamic>),
      ];
    } on TypeError catch (e) {
      throw BadResponseException('countries: $e');
    } on FormatException catch (e) {
      throw BadResponseException('countries: ${e.message}');
    }
  }
}
