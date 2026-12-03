import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    this._prefs, {
    this.dark = false,
    this.region = 'Europe',
    this.avatarPath,
  });

  static const regions = [
    'All',
    'Africa',
    'Americas',
    'Asia',
    'Europe',
    'Oceania',
  ];

  final SharedPreferencesAsync _prefs;
  bool dark;
  String region;
  String? avatarPath;

  Future<void> setDark(bool v) async {
    dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setRegion(String v) async {
    region = v;
    notifyListeners();
    await _prefs.setString('region', v);
  }

  Future<void> setAvatar(String path) async {
    avatarPath = path;
    notifyListeners();
    await _prefs.setString('avatarPath', path);
  }
}
