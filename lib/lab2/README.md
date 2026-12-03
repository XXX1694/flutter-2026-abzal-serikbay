# Travel Planner

A Flutter client for two REST resources: a country catalogue from REST Countries (read-only, search through the API's own query) and a collection of the user's trips with create, edit and delete. Seven screens: login, catalogue list, country detail, my trips, trip form, settings with profile photo, About.

## Run

```
flutter pub get
flutter run --dart-define=USE_FAKES=true                      # no network, deterministic fakes
flutter run --dart-define-from-file=env/local.json            # real hosts
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Sign in with any valid email and a password of 8+ characters. The password `wrongpass` is rejected on purpose, to show the server-error path.

`TRIPS_HOST` in `env/*.json` is a placeholder (`YOUR_PROJECT_ID.mockapi.io`). Put a real MockAPI.io host there to use the real trips backend (routes `/api/v1/trips`).

## Architecture

1. `lib/core/` has `api/` (one `ApiClient` per host, sealed `ApiException`), `storage/` (secure token), `widgets/` (the shared loading, error, message and banner views), `env.dart`, `routes.dart`.
2. `lib/features/<name>/` holds model, repository interface, `Http…` and `Fake…` repository, `ChangeNotifier`, screens.
3. Only `core/api` and `*_repository.dart` know HTTP; `tool/check_layers.sh` checks it.
4. `main.dart` is the composition root: it picks Http or Fake repositories from `USE_FAKES` and provides the models.
5. Screens `watch` in `build`, `read` in callbacks, and switch exhaustively over `ApiException`.

## Tests

53 tests, all offline, about 2 seconds (`flutter test`): the API client, `read` helper, both models' `fromJson` and round trip, both repositories through `MockClient`, the cache, the notifiers, the list screens (error and Retry, empty, grid at 600 px), the form (`PopScope`, validators), settings and auth.

## Checks

```
$ flutter analyze
No issues found!

$ dart format --set-exit-if-changed lib test
Formatted 55 files (0 changed)

$ flutter test
All tests passed!   (53 tests)

$ sh tool/check_layers.sh
(no output)
```

## Team

| Area | Owner |
|---|---|
| everything (core, catalogue, trips, auth, settings, tests, release) | Abzal Serikbay |

One person, no pair. See `TEAM.md`.

## Decisions

1. The catalogue and the collection use two `ApiClient` instances, so the bearer token never goes to the public API. (Abzal Serikbay)
2. Search goes through `/v3.1/name/{q}` and a debounce of 400 ms; an empty query lists the default region, which is a setting. (Abzal Serikbay)
3. A 404 from a name search means "no results" and becomes an empty list, not an error. (Abzal Serikbay)
4. Fakes live in `lib/` so the app itself runs with `USE_FAKES=true`; they are deterministic and fail on a flag. (Abzal Serikbay)
5. `fromJson` reads fields through one `read<T>` helper; a wrong type becomes a `FormatException` naming the field, and the repository turns it into `BadResponseException`. (Abzal Serikbay)
6. The list after create, edit or delete shows the server's answer, never a local guess. (Abzal Serikbay)
7. The cache is one file with the last good catalogue list in the documents directory. (Abzal Serikbay)
8. The trip status is a method on the model that takes `now`, so it can be tested. (Abzal Serikbay)
9. The end date must be after the start date; the rule is a static method on `Trip` with its own test. (Abzal Serikbay)
10. The trips badge uses `select` so it rebuilds only when the count changes. (Abzal Serikbay)

## Not done yet

- Release keystore, signed release APK, `keytool -printcert` output (R40, R43).
- App icon (adaptive), Android 12 splash (R42).
- Two screenshots, Postman screenshots in `docs/`, the pre-release checklist (R44, R45).
- GitHub Releases v1.0.0 and v1.0.1, pull-request history, a second contributor (R2, R3, R44).
- A real MockAPI.io project for trips; a planted-crash trace (R38).
- Running on a real phone over mobile data; DevTools proof of the double tap.
