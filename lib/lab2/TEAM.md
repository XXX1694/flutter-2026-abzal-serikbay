# Team

The Lab 2 text asks for a pair. This project was done by one person, who owns every area below. No pair was formed, so there are no reviewer pull requests and `git shortlog -sn` will show one name. This is stated here plainly instead of filling the table with a second name.

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| lib/core/api, lib/core/storage, lib/core/widgets | Abzal Serikbay | none (no pair) |
| lib/features/catalogue | Abzal Serikbay | none |
| lib/features/trips | Abzal Serikbay | none |
| lib/features/auth, settings, profile, about, home | Abzal Serikbay | none |
| test/ | Abzal Serikbay | none |
| release | Abzal Serikbay | none |

## Backend

- Catalogue: REST Countries, `https://restcountries.com/v3.1` (public, read-only).
- Collection (trips): `HttpTripRepository` talks to a configurable host, `Env.tripsHost` (`--dart-define=TRIPS_HOST=...`), with MockAPI.io-style routes: `GET/POST /api/v1/trips`, `GET/PUT/DELETE /api/v1/trips/{id}`.
- Honest status: no MockAPI.io project was created for this repository. The host in `env/*.json` is a placeholder (`YOUR_PROJECT_ID.mockapi.io`). What was actually verified: the HTTP behaviour through `MockClient` in the tests, and the whole app through `--dart-define=USE_FAKES=true`.

## Workflow

Single author, commits straight to a feature branch and merged by the author. No pull-request review took place.

## Contributions

Not applicable for one author. `git shortlog -sn` should be pasted here on the day of the defence.

## Decisions

1. Combination REST Countries + trips, chosen from the lab's list. (Abzal Serikbay)
2. Two `ApiClient` instances, one per host; the catalogue one never sends the token. (Abzal Serikbay)
3. Fakes live in `lib/` next to the real repositories so the app itself can run with `USE_FAKES=true`. (Abzal Serikbay)
4. Cache is one file with the last good list, not one per query. (Abzal Serikbay)
5. Sign-in is a fake in `AuthModel`; password `wrongpass` is rejected to show the server-error path. (Abzal Serikbay)
