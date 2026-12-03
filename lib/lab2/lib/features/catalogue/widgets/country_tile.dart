import 'package:flutter/material.dart';

import '../country.dart';

class CountryTile extends StatelessWidget {
  const CountryTile(this.country, {super.key, required this.onTap});
  final Country country;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: Text(country.flag, style: const TextStyle(fontSize: 28)),
        title: Text(country.name.common),
        subtitle: Text(
          [
            country.capital ?? '—',
            country.region,
            country.populationLabel,
          ].join(' · '),
        ),
        onTap: onTap,
      ),
    );
  }
}
