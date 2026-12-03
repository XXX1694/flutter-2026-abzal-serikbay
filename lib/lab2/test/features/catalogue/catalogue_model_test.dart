import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/fake_catalogue_repository.dart';

void main() {
  test('load fills items for the default region', () async {
    final m = CatalogueModel(FakeCatalogueRepository());
    await m.load();
    expect(m.items.map((c) => c.code), ['FR', 'IT']);
    expect(m.loading, false);
    expect(m.error, isNull);
  });

  test('load with no connection sets the error', () async {
    final m = CatalogueModel(FakeCatalogueRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, false);
  });

  test('search goes through the repository query', () async {
    final m = CatalogueModel(FakeCatalogueRepository());
    await m.search('jap');
    expect(m.items.single.code, 'JP');
  });

  test('a slow older answer does not overwrite the newer one', () async {
    final m = CatalogueModel(
      FakeCatalogueRepository(delay: const Duration(milliseconds: 20)),
    );
    final first = m.search('jap');
    final second = m.search('ita');
    await Future.wait([first, second]);
    expect(m.items.single.code, 'IT');
  });
}
