import '../../core/json.dart';

class CountryName {
  const CountryName({required this.common, required this.official});

  factory CountryName.fromJson(Map<String, dynamic> json) => CountryName(
    common: read<String>(json, 'common'),
    official: read<String>(json, 'official'),
  );

  final String common;
  final String official;

  Map<String, dynamic> toJson() => {'common': common, 'official': official};
}
