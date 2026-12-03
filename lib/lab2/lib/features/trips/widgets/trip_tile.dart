import 'package:flutter/material.dart';

import '../trip.dart';

class TripTile extends StatelessWidget {
  const TripTile(
    this.trip, {
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = trip.statusAt(DateTime.now());
    return ListTile(
      title: Text(trip.country),
      subtitle: Text(
        '${Trip.formatDate(trip.startDate)} – ${Trip.formatDate(trip.endDate)}'
        ' · ${trip.nights} nights · \$${trip.budget.toStringAsFixed(0)}',
      ),
      leading: CircleAvatar(child: Text('${trip.rating}')),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chip(label: Text(status.name)),
          PopupMenuButton<bool>(
            onSelected: (edit) => edit ? onEdit() : onDelete(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: true, child: Text('Edit')),
              PopupMenuItem(value: false, child: Text('Delete')),
            ],
          ),
        ],
      ),
      onTap: onEdit,
    );
  }
}
