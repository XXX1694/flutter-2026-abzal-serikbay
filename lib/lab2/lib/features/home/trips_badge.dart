import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../trips/trips_model.dart';

class TripsBadge extends StatelessWidget {
  const TripsBadge({super.key});

  @override
  Widget build(BuildContext context) {
    // select: rebuild only when the trip count changes, not on loading or error
    final count = context.select<TripsModel, int>((m) => m.items.length);
    return Badge(
      label: Text('$count'),
      isLabelVisible: count > 0,
      child: const Icon(Icons.luggage),
    );
  }
}
