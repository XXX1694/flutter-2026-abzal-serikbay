import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/routes.dart';
import '../../core/widgets/error_message.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/message_view.dart';
import 'trip.dart';
import 'trip_form_screen.dart';
import 'trips_model.dart';
import 'widgets/trip_list.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  Future<void> _openForm(BuildContext context, Trip? trip) async {
    final TripFormArgs args = (trip: trip, country: null);
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: args,
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Saved ${saved.country}')));
  }

  Future<bool> _delete(BuildContext context, Trip trip) async {
    final model = context.read<TripsModel>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete trip to ${trip.country}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    try {
      await model.remove(trip);
      return true;
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TripsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      body: _body(context, m),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _body(BuildContext context, TripsModel m) {
    if (m.loading) return const LoadingView();
    final error = m.error;
    if (error != null) return ErrorView(error, onRetry: m.load);
    if (m.items.isEmpty) {
      return MessageView(
        Icons.luggage,
        'No trips yet',
        actionLabel: 'Plan a trip',
        onAction: () => _openForm(context, null),
      );
    }
    return TripList(
      m.items,
      onEdit: (t) => _openForm(context, t),
      onDelete: (t) => _delete(context, t),
    );
  }
}
