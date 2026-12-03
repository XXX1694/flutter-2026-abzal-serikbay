import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/catalogue_screen.dart';
import 'package:travel_planner/features/catalogue/fake_catalogue_repository.dart';

Widget app(CatalogueModel model) => ChangeNotifierProvider.value(
  value: model,
  child: const MaterialApp(home: CatalogueScreen()),
);

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    final repo = FakeCatalogueRepository(fail: true);
    final model = CatalogueModel(repo);
    await model.load();
    await tester.pumpWidget(app(model));
    expect(find.text('No connection'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('France'), findsOneWidget);
  });

  testWidgets('shows a grid from 600 px and a list below', (tester) async {
    final model = CatalogueModel(FakeCatalogueRepository());
    await model.load();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(model));
    expect(find.byType(GridView), findsOneWidget);
    tester.view.physicalSize = const Size(400, 900);
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);
    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('an empty result shows a sentence and an action', (tester) async {
    final model = CatalogueModel(FakeCatalogueRepository());
    await model.search('zzz');
    await tester.pumpWidget(app(model));
    expect(find.text('No countries found'), findsOneWidget);
    expect(find.text('Clear search'), findsOneWidget);
  });
}
