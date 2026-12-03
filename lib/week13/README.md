# Practice 13 — Where Things Go

Feature-first layout, repository interface with a fake, tests.

- `lib/core/`, `lib/features/<name>/`, `test/` mirrors `lib/`
- `HttpUserRepository(` appears only in `main.dart`
- Demo mode: swap the commented line in `main.dart` to `FakeUserRepository`

## Checks
```
$ flutter analyze
No issues found!
$ dart format .
no diff
$ flutter test
+10: All tests passed!
$ tool/check_layers.sh
```
