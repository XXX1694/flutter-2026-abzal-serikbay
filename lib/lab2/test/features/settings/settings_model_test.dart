import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:travel_planner/features/settings/settings_model.dart';

void main() {
  test('settings are written to shared preferences', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = SharedPreferencesAsync();
    final s = SettingsModel(prefs);
    await s.setDark(true);
    await s.setRegion('Asia');
    expect(await prefs.getBool('darkMode'), true);
    expect(await prefs.getString('region'), 'Asia');
    expect(s.region, 'Asia');
  });
}
