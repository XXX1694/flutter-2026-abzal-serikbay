import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../trips/trip.dart';
import '../trips/trip_form_screen.dart';
import 'country.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen(this.country, {super.key});
  final Country country;

  Future<void> _open(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No app can open this')));
    }
  }

  Future<void> _add(BuildContext context) async {
    final TripFormArgs args = (trip: null, country: country.name.common);
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: args,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Added ${saved.country}')));
  }

  @override
  Widget build(BuildContext context) {
    final maps = country.maps;
    return Scaffold(
      appBar: AppBar(title: Text(country.name.common)),
      body: ListView(
        children: [
          ListTile(
            leading: Text(country.flag, style: const TextStyle(fontSize: 32)),
            title: Text(country.name.common),
            subtitle: Text(country.name.official),
          ),
          ListTile(
            leading: const Icon(Icons.location_city),
            title: Text(country.capital ?? '—'),
            subtitle: const Text('Capital'),
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: Text(country.region),
            subtitle: const Text('Region'),
          ),
          ListTile(
            leading: const Icon(Icons.groups),
            title: Text(country.populationLabel),
            subtitle: const Text('Population'),
          ),
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(
              country.languages.isEmpty
                  ? '—'
                  : country.languages.values.join(', '),
            ),
            subtitle: const Text('Languages'),
          ),
          ListTile(
            leading: const Icon(Icons.map),
            title: const Text('Open in maps'),
            enabled: maps != null,
            onTap: maps == null ? null : () => _open(context, Uri.parse(maps)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add),
              label: const Text('Add to my collection'),
            ),
          ),
        ],
      ),
    );
  }
}
