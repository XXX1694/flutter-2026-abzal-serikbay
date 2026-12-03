import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip_form_screen.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

Future<NavigatorState> open(WidgetTester tester, TripFormArgs args) async {
  final model = TripsModel(FakeTripRepository());
  await model.load();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: model,
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => TripFormScreen(args)),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return tester.state<NavigatorState>(find.byType(Navigator));
}

void main() {
  const TripFormArgs blank = (trip: null, country: 'Peru');

  testWidgets('a clean form closes without asking', (tester) async {
    final nav = await open(tester, blank);
    await nav.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a dirty form asks before closing', (tester) async {
    final nav = await open(tester, blank);
    await tester.enterText(find.widgetWithText(TextFormField, 'Notes'), 'hi');
    await tester.pump();
    await nav.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('New trip'), findsOneWidget);
  });

  testWidgets('Save with empty dates shows validators and does not ask', (
    tester,
  ) async {
    await open(tester, blank);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Pick a date'), findsNWidgets(2));
    expect(find.text('Discard changes?'), findsNothing);
  });
}
