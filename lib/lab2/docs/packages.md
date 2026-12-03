# Packages

Versions are from `pubspec.lock`. Publisher, platforms and dependencies are what I know about each package. Release dates and pub points were not checked against pub.dev for this write-up and are marked "not checked".

| Package | Version | Publisher | Platforms | Release date / points | Verdict |
|---|---|---|---|---|---|
| http | 1.6.0 | dart.dev | all | not checked | The standard Dart HTTP client; `MockClient` from `http/testing.dart` is what the repository tests are built on. Kept. |
| provider | 6.1.5+1 | flutter.dev | all | not checked | Small, official-adjacent wrapper over `InheritedWidget`; gives `watch` / `read` / `select` used in the lab. Kept. |
| shared_preferences | 2.5.5 | flutter.dev | Android, iOS, web, desktop | not checked | Right place for dark mode, default region and the avatar path; the async API is read once before `runApp`. Kept. |
| flutter_secure_storage | 10.3.4 | not checked (community plugin, not flutter.dev) | Android, iOS, web, desktop | not checked | Keychain / Keystore storage for the token; community-maintained, so it is the one package to watch for upgrades. Kept. |
| path_provider | 2.1.5 | flutter.dev | Android, iOS, web (limited), desktop | not checked | Gives `getApplicationDocumentsDirectory()` for the catalogue cache and the avatar. Kept. |
| image_picker | 1.2.2 | flutter.dev | Android, iOS, web, desktop (limited) | not checked | Camera and gallery for the profile photo; returns null on Cancel. Kept. |
| permission_handler | 13.0.2 | Baseflow | Android, iOS, web, desktop (partial) | not checked | Needed for the camera permission flow with `openAppSettings()`; on iOS the camera and photos permissions are compiled in only through the Podfile macros. Kept. |
| url_launcher | 6.3.2 | flutter.dev | all | not checked | `launchUrl` for the maps link; the `queries` block in the Android manifest is required for it. Kept. |
| package_info_plus | 9.0.1 | fluttercommunity.dev | all | not checked | Reads version and build number for the About screen. Kept. |
| flutter_lints | 6.0.0 (dev) | flutter.dev | n/a | not checked | The recommended lint set; `unawaited_futures` and `avoid_print` are added on top. Kept. |
| shared_preferences_platform_interface | 2.4.2 (dev) | flutter.dev | n/a | not checked | Used only in a test to install `InMemorySharedPreferencesAsync`. Kept as a dev dependency. |
| flutter_test (SDK) | SDK | Flutter SDK | n/a | n/a | Part of the SDK. |

Dependencies of each package are not listed here; they are in `pubspec.lock`.
