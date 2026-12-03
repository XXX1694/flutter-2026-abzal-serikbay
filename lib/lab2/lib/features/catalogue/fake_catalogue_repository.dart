import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'country.dart';
import 'country_name.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({
    this.fail = false,
    this.delay = Duration.zero,
    this.fromCache = false,
  });

  bool fail;
  final Duration delay;
  final bool fromCache;

  static const countries = [
    Country(
      code: 'KZ',
      name: CountryName(
        common: 'Kazakhstan',
        official: 'Republic of Kazakhstan',
      ),
      capital: 'Astana',
      region: 'Asia',
      population: 19600000,
      flag: '🇰🇿',
      maps: 'https://goo.gl/maps/kazakhstan',
      languages: {'kaz': 'Kazakh', 'rus': 'Russian'},
    ),
    Country(
      code: 'JP',
      name: CountryName(common: 'Japan', official: 'Japan'),
      capital: 'Tokyo',
      region: 'Asia',
      population: 125700000,
      flag: '🇯🇵',
      maps: 'https://goo.gl/maps/japan',
      languages: {'jpn': 'Japanese'},
    ),
    Country(
      code: 'FR',
      name: CountryName(common: 'France', official: 'French Republic'),
      capital: 'Paris',
      region: 'Europe',
      population: 67390000,
      flag: '🇫🇷',
      maps: 'https://goo.gl/maps/france',
      languages: {'fra': 'French'},
    ),
    Country(
      code: 'IT',
      name: CountryName(common: 'Italy', official: 'Italian Republic'),
      capital: 'Rome',
      region: 'Europe',
      population: 59110000,
      flag: '🇮🇹',
      maps: 'https://goo.gl/maps/italy',
      languages: {'ita': 'Italian'},
    ),
    Country(
      code: 'BR',
      name: CountryName(
        common: 'Brazil',
        official: 'Federative Republic of Brazil',
      ),
      capital: 'Brasilia',
      region: 'Americas',
      population: 212600000,
      flag: '🇧🇷',
      languages: {'por': 'Portuguese'},
    ),
    Country(
      code: 'EG',
      name: CountryName(common: 'Egypt', official: 'Arab Republic of Egypt'),
      capital: 'Cairo',
      region: 'Africa',
      population: 102300000,
      flag: '🇪🇬',
      maps: 'https://goo.gl/maps/egypt',
      languages: {'ara': 'Arabic'},
    ),
  ];

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
    final q = query.toLowerCase();
    final items = [
      for (final c in countries)
        if (q.isNotEmpty
            ? c.name.common.toLowerCase().contains(q)
            : region == null || c.region == region)
          c,
    ];
    return (items: items, fromCache: fromCache);
  }
}
