# Interview answers

Three sentences each: definition · where I use it · one level deeper. Draft answers, to be rehearsed out loud.

1. **StatelessWidget vs StatefulWidget.** Stateless has no mutable state, Stateful keeps a `State` object. I use Stateful for forms (`_LoginScreenState` owns its controllers). The `State` outlives rebuilds of the widget, which is why controllers live there.
2. **What is `BuildContext`?** A handle to the widget's place in the element tree. `context.read<UsersModel>()` finds the nearest provider above it. A context from before an `await` may be unmounted, so I check `mounted`.
3. **`setState`.** Marks the `State` dirty and schedules a rebuild. Used for local UI state like the in-flight flag. It does not belong to shared state; that goes to a `ChangeNotifier`.
4. **`const` constructors.** Compile-time constants, so Flutter can reuse the instance and skip the rebuild. Every leaf like `Icon` or `SizedBox` in my screens. A `const` widget is canonicalised: two equal `const` calls are one object.
5. **Keys.** Identify a widget between rebuilds. `ValueKey(_fail)` in `ListWarmup` recreates the provider when the switch changes. Without a key, `State` is matched by type and position.
6. **Future vs Stream.** A Future is one value later, a Stream is many. `UsersModel.load()` is a Future. A Stream needs a subscription that must be cancelled in `dispose`.
7. **async/await.** Syntax over Futures that lets code read top to bottom. `await _repo.getAll()` in `UsersModel.load`. The rest of the function runs as a continuation, so state may have changed meanwhile.
8. **provider.** A wrapper over `InheritedWidget` for passing and listening to objects. `MultiProvider` in `main.dart`. `ChangeNotifierProvider` disposes the model for me.
9. **ChangeNotifier.** A class with `notifyListeners()`. `SettingsModel` calls it before the disk write so the screen does not wait. Listeners are called synchronously.
10. **watch / read / select.** `watch` rebuilds on every change, `read` is a one-time lookup for callbacks, `select` rebuilds only when a chosen part changes. `watch` in `build`, `read` in `onPressed`. `read` in `build` would silently never update.
11. **Layers.** Screens watch models, models use repositories, repositories touch the world. `tool/check_layers.sh` proves it by grep. The compiler has no opinion about layers.
12. **Repository pattern.** Hides where data comes from behind an interface. `UserRepository` with `HttpUserRepository` and a fake. It lets the model be tested without a network.
13. **Dependency injection.** Dependencies arrive through the constructor. `UsersModel(repo)`; only `main.dart` names `HttpUserRepository`. That is what makes the fake possible.
14. **JSON `int` vs `double`.** JSON has one number type; Dart has two. `json['x'] as double` crashes when the server sends `1`. Read as `num` and call `.toDouble()`.
15. **Null safety.** Types are non-nullable unless marked `?`. `website` is `String?` in `User`. Every read from `shared_preferences` is nullable and gets `??`.
16. **Error handling in HTTP.** Map status and exceptions to a sealed `ApiException`. `SocketException` becomes `NoConnectionException` in `ApiClient._send`. A sealed class makes the `switch` on screens exhaustive.
17. **Where to store what.** `shared_preferences` for settings, secure storage for tokens, a file in Documents for data. Token in `SecureStore`, list in `users.json`. Temporary directory can be cleared by the OS.
18. **Permissions.** Declare, request at the moment of use, handle every status. `ProfileScreen._takePhoto` switches on `PermissionStatus`. `permanentlyDenied` needs my own dialog and `openAppSettings()`.
19. **Testing levels.** Unit tests for logic, widget tests for one screen, integration for the whole app. `users_model_test.dart` and `users_screen_test.dart`. A unit test never touches the network, disk or clock.
20. **Release.** A signed build with its own id, version and environment. `version: 1.0.1+2`, `--dart-define-from-file=env/prod.json`. The key is gitignored and the `applicationId` cannot change later.

## Stories

**Bug.** Symptom: the app crashed on parsing users. First guess: the server was down. What found it: the trace pointed to `Geo.fromJson` line 5 — `lat` arrived as a number, not a string. Fix: the repository maps the `TypeError` to `BadResponseException`. Habit: reproduce in a test before touching the code.

**Design decision.** The repository sits behind an interface. The alternative was calling `http` from the model; it would have cost every test a network.

**Differently.** I would write the fake repository first and build screens against it; the real API quirks arrived late.
