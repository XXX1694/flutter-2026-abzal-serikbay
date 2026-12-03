# Practice 13 — Where Things Go

## Level 2
`UsersModel` that built its own repository: the first line I cannot write in a test is the arrange step — there is nothing to put a fake into.

## Level 4
A widget can be `const`, has its own rebuild scope, shows up by name in DevTools and can be tested alone; a `_buildHeader()` method can do none of that.

## Level 5 — the trace
```
type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/user.dart:5:35)
#1      main (.../trace.dart:3:7)
```
- message: `double` came where a `String` was cast
- first own frame: `Geo.fromJson`, `user.dart` line 5, column 35
- path: `HttpUserRepository.getAll` → `User.fromJson` → `Address.fromJson` → `Geo.fromJson`, called from `UsersModel.load`
- data: field `address.geo.lat` of a user, sent as `-37.3159` instead of `"-37.3159"`

#0 is the right place to throw — the cast states the contract. It is the wrong place to fix — the model cannot know what to show the user. The repository maps the `TypeError` to `BadResponseException('users: ...')` and the screen shows the generic error. Test: `user_repository_test.dart`, "lat as a number becomes BadResponseException".
