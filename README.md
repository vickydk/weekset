# Weekset

The shared week between a trainer and a client. Android and iOS, one Flutter codebase.

How to work in this repo is in [AGENTS.md](AGENTS.md). Product scope is the Weekset page in Notion.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
flutter run -t lib/widgetbook.dart
```

## Settings

Pass these with `--dart-define=NAME=value`. No value belongs in the repository.

| Name | What it does |
| --- | --- |
| `API_URL` | Address of the Weekset API. Local: `http://localhost:8080` on iOS, `http://10.0.2.2:8080` on the Android emulator. A release build needs `https`. |
| `SHOW_CENTER_ROLES` | `true` shows manager and center registration. |
| `FIREBASE_API_KEY`, `FIREBASE_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_ANDROID_APP_ID`, `FIREBASE_IOS_APP_ID` | Push alerts. They stay off while these are empty. |

## Android release

- `WEEKSET_KEY_PROPERTIES` names a file outside this repository with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`. Without it the build uses the debug key, which no store accepts.
- The environment variable `ORG_GRADLE_PROJECT_weeksetLinkHost` sets the host of `https` invite links. `weekset://join` and `weekset://reset` always work.
- Do not run `flutter test` during a release build. Both write the same generated plugin file, and the build can fail.

## Words

Clients and trainers read the app in English or Bahasa Indonesia. Change both files in `lib/l10n`, then run `flutter gen-l10n`.
