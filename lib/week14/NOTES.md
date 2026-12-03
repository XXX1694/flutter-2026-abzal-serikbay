# Practice 14 notes

- `1.0.1+2`: `1.0.1` is for people, `+2` is the build number (versionCode) the store reads; the `+N` must grow on every upload.
- `.jks` and `key.properties` are gitignored. Anyone with the key and applicationId could publish an update as me; Play App Signing keeps the real signing key at Google. Scrub a file from history: `git filter-repo --path <file> --invert-paths` (or `git filter-branch`), then force-push.
- `--dart-define` is a compile-time constant; a tester's runtime host must be stored in `shared_preferences`, and only in `kDebugMode`, otherwise a release build could be pointed at any server.
- Bytes: arm64 release APK 17.4 MB.
- Keystore: `~/upload-keystore.jks`, alias `upload`. Back it up outside this laptop.
- `permission_handler` is pinned to `^12.0.1`: version 13 pulls `permission_handler_android` 14, whose Gradle script does not compile with this project's Android Gradle Plugin.
- On the phone About shows `1.0.1 (2002)`, not `(2)`: with `--split-per-abi` Flutter adds 2000 to the versionCode for arm64, so the store sees 2002. The spec's `(2)` would come from a build without splits.
- The release build shows no Developer host tile in Settings: the `kDebugMode` gate works.
- Not done: install over mobile data (the phone has no SIM); the phone was on Wi-Fi.
