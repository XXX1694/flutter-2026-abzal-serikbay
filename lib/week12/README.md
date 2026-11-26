# Practice 12 — Survive a Restart

The users app keeps settings, a token, the last list and a photo across restarts.

- **Settings** — `lib/features/settings/`: dark mode and city filter in `shared_preferences`, read in `main()` before `runApp`
- **Token** — `lib/core/storage/secure_store.dart`: `flutter_secure_storage`, added as `Authorization: Bearer` by `ApiClient`
- **Offline list** — `lib/features/users/users_cache.dart`: `users.json` in Documents, banner when the data is from the cache
- **Photo** — `lib/features/profile/profile_screen.dart`: `image_picker` + `permission_handler`, all four statuses
- **Links** — `user_detail_screen.dart`: `mailto:`, `tel:`, `https:` through `launchUrl`

Notes: [NOTES.md](NOTES.md)
