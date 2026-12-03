import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../catalogue_model.dart';
import '../country.dart';
import 'country_tile.dart';

class CountryList extends StatelessWidget {
  const CountryList(this.countries, {super.key});
  final List<Country> countries;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<CatalogueModel>().load,
      child: LayoutBuilder(
        builder: (context, constraints) {
          Widget tile(int i) => CountryTile(
            countries[i],
            onTap: () => Navigator.pushNamed(
              context,
              Routes.country,
              arguments: countries[i],
            ),
          );
          if (constraints.maxWidth >= 600) {
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 320,
                mainAxisExtent: 88,
              ),
              itemCount: countries.length,
              itemBuilder: (_, i) => tile(i),
            );
          }
          return ListView.builder(
            itemCount: countries.length,
            itemBuilder: (_, i) => tile(i),
          );
        },
      ),
    );
  }
}
