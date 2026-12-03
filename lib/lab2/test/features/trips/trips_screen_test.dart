import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';
import 'package:travel_planner/features/trips/trips_screen.dart';

Widget app(TripsModel model) => ChangeNotifierProvider.value(
  value: model,
  child: const MaterialApp(home: TripsScreen()),
);

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    final repo = FakeTripRepository(fail: true);
    final model = TripsModel(repo);
    await model.load();
    await tester.pumpWidget(app(model));
    expect(find.text('No connection'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Japan'), findsOneWidget);
  });

  testWidgets('shows the empty state with an action', (tester) async {
    final model = TripsModel(FakeTripRepository(seed: false));
    await model.load();
    await tester.pumpWidget(app(model));
    expect(find.text('No trips yet'), findsOneWidget);
    expect(find.text('Plan a trip'), findsOneWidget);
  });

  testWidgets('delete asks first and keeps the trip on Cancel', (tester) async {
    final model = TripsModel(FakeTripRepository());
    await model.load();
    await tester.pumpWidget(app(model));
    await tester.tap(find.byType(PopupMenuButton<bool>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete trip to Japan?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(model.items.length, 2);
    await tester.tap(find.byType(PopupMenuButton<bool>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(model.items.length, 1);
  });
}
