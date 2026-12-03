import '../../core/json.dart';
import 'country_name.dart';

class Country {
  const Country({
    required this.code,
    required this.name,
    this.capital,
    required this.region,
    required this.population,
    this.flag = '',
    this.maps,
    this.languages = const {},
  });

  factory Country.fromJson(Map<String, dynamic> json) => Country(
    code: read<String>(json, 'cca2'),
    name: CountryName.fromJson(read<Map<String, dynamic>>(json, 'name')),
    capital: read<List<dynamic>?>(
      json,
      'capital',
    )?.whereType<String>().firstOrNull,
    region: read<String>(json, 'region'),
    population: read<num>(json, 'population').toInt(),
    flag: read<String?>(json, 'flag') ?? '',
    maps: _maps(read<Map<String, dynamic>?>(json, 'maps')),
    languages: {
      for (final e
          in (read<Map<String, dynamic>?>(json, 'languages') ?? {}).entries)
        e.key: '${e.value}',
    },
  );

  static String? _maps(Map<String, dynamic>? json) =>
      json == null ? null : read<String?>(json, 'googleMaps');

  final String code;
  final CountryName name;
  final String? capital;
  final String region;
  final int population;
  final String flag;
  final String? maps;
  final Map<String, String> languages;

  String get populationLabel {
    if (population >= 1000000) {
      return '${(population / 1000000).toStringAsFixed(1)} M';
    }
    if (population >= 1000) return '${(population / 1000).round()} K';
    return '$population';
  }

  Map<String, dynamic> toJson() => {
    'cca2': code,
    'name': name.toJson(),
    'capital': [?capital],
    'region': region,
    'population': population,
    'flag': flag,
    'maps': {'googleMaps': maps},
    'languages': languages,
  };

  @override
  bool operator ==(Object other) => other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
