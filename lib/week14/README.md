# Practice 14 — Ship It

Users app with identity, signing, environments, icon, splash and an About screen.

## Run
```
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Checks
```
flutter analyze  -> No issues found!
flutter test     -> 10 tests passed
tool/check_layers.sh -> (nothing)
```

## Pre-release checklist
Only what was actually done on this machine is ticked.
- [x] applicationId `kz.abzal.users`, versionCode / versionName from `flutter.*`
- [x] `version: 1.0.1+2`
- [x] key outside the repo, `*.jks` and `android/key.properties` gitignored
- [x] release signed with own key (`apksigner verify --print-certs`: CN=Abzal)
- [x] `Env` is the only file with `fromEnvironment`
- [x] `env/local.json`, `env/prod.json`
- [x] icon (adaptive) and splash (Android 12)
- [x] app name "Users"
- [x] INTERNET in the main manifest
- [x] arm64 APK with `--obfuscate --split-debug-info`, copied to `releases/1.0.1+2/`
- [x] About screen shows version, mode, env, host
- [ ] installed on a real phone over mobile data
- [ ] GitHub Release v1.0.1 with the APK
- [ ] `screenshot_about_release.png`, `screenshot_release_page.png`
