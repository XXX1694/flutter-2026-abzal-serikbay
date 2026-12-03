import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/auth/auth_model.dart';

import '../../fakes/memory_store.dart';

void main() {
  test('login saves the token and logout deletes it', () async {
    final store = MemoryStore();
    final auth = AuthModel(store);
    await auth.login('a@b.co', 'password1');
    expect(auth.signedIn, true);
    expect(store.token, isNotNull);
    await auth.logout();
    expect(auth.signedIn, false);
    expect(store.token, isNull);
  });

  test('a rejected password throws UnauthorizedException', () {
    final auth = AuthModel(MemoryStore());
    expect(
      auth.login('a@b.co', 'wrongpass'),
      throwsA(isA<UnauthorizedException>()),
    );
  });
}
