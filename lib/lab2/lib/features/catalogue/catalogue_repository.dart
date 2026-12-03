import 'country.dart';

typedef CountriesResult = ({List<Country> items, bool fromCache});

abstract interface class CatalogueRepository {
  Future<CountriesResult> search({String query = '', String? region});
}
