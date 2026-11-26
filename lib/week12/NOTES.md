# Practice 12 — notes

## Package verdicts
Written from what I know of the packages, not re-checked on pub.dev today.
- `shared_preferences` — published by flutter.dev, all platforms, key-value settings.
- `flutter_secure_storage` — Keychain on iOS, Keystore on Android; for tokens.
- `path_provider` — flutter.dev, finds Documents and Temporary directories.
- `image_picker` — flutter.dev, camera and gallery.
- `permission_handler` — community package, one API for all runtime permissions; pinned to `^12.0.1` because 13 does not build with this project's Gradle.
- `url_launcher` — flutter.dev, opens `https:`, `mailto:`, `tel:`.

## Caret
`^1.2.0` accepts `1.2.0` up to but not including `2.0.0`, and refuses `2.x`. `pubspec.lock` is committed for an app so every build uses the same versions.

## Where a token would go
`prefs.setString('token', …)` writes a plain plist (iOS) or XML (Android) file in the app folder; a backup, root or a cable can read it. Keychain can survive an uninstall on iOS; Android may drop the keys when the lock screen is removed.

## Permission sequence
Not measured on a device; run on the iOS simulator only.
