import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../trip.dart';
import '../trips_model.dart';
import 'trip_tile.dart';

class TripList extends StatelessWidget {
  const TripList(
    this.trips, {
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Trip> trips;
  final void Function(Trip trip) onEdit;
  final Future<bool> Function(Trip trip) onDelete;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<TripsModel>().load,
      child: ListView.builder(
        itemCount: trips.length,
        itemBuilder: (context, i) {
          final t = trips[i];
          return Dismissible(
            key: ValueKey(t.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Theme.of(context).colorScheme.errorContainer,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.delete),
            ),
            confirmDismiss: (_) => onDelete(t),
            child: TripTile(
              t,
              onEdit: () => onEdit(t),
              onDelete: () => onDelete(t),
            ),
          );
        },
      ),
    );
  }
}
