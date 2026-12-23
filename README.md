<img src="ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png" width="96" alt="Weekset app icon: seven bars on charcoal, one of them lime">

# Weekset

The training record a trainer and a client share, with the week built around it.

After each session the trainer writes down the exercises, sets, load and a note. The client can read it and cannot edit it. To get there, the trainer publishes open hours and the client asks for one.

This repository is the Android and iOS app, built from one Flutter codebase. It needs the [Weekset API](https://github.com/vickydk/weekset-api).

**Status:** built for a first pilot with one trainer and a few clients. It is not in a store, the API is not hosted yet, and nothing has been checked on a real phone. [What is left before the pilot](docs/phase-2-decisions.md#before-the-pilot).

## Who it is for

| Person | What they do in Weekset |
| --- | --- |
| **Trainer** | Publishes hours, answers requests, writes the session log, keeps the session balance, plans solo days. Works alone or at a fitness center. |
| **Client** | Asks for an hour or a fixed week, reads their session logs and progress, follows a solo day. Joins with an invite. |
| **Manager and center** | Run branches, people and the timetable. They never see a workout note. Hidden during the pilot. |

## What it does

- **The week.** Open hours, requests, a fixed week that repeats for eight weeks, moving or cancelling one date, and the trainer's own cancel limit.
- **The session log.** Starts from the client's last log. It is kept on the phone first and sent when there is a signal.
- **Session balance.** Sessions left, with a history the client can check.
- **Solo day.** Exercises from a library of twelve movements for a day without the trainer.
- **Progress, goal and limits.** Each exercise over time, and what the trainer should know.
- **Reminders.** One day and two hours before a confirmed session, from the client's own phone, if they turn them on.
- **Center tools**, hidden during the pilot: branches, people, a cover trainer and the weekly summary.

Not in scope now: payments, chat, body metrics, wearables, web and desktop. Weekset is not a booking app or a class marketplace.

## Run it

You need Flutter with Dart 3.13.1 or newer, plus Xcode for iOS or Android Studio for Android.

1. Start the API on port 8080, with a Firebase project or with the emulator. Its [README](https://github.com/vickydk/weekset-api#run-it) has the steps.
2. Get the packages and start the app. With the emulator you need no Firebase project:

   ```bash
   flutter pub get
   flutter run --dart-define=FIREBASE_AUTH_EMULATOR=localhost:9099
   ```

   With a Firebase project, copy `config/firebase.example.json` to `config/firebase.json`, fill it in, and run:

   ```bash
   flutter run --dart-define-from-file=config/firebase.json
   ```

   The iOS simulator finds the API at `http://localhost:8080`. The Android emulator also needs `--dart-define=API_URL=http://10.0.2.2:8080`.

3. Tap **Create account**, then **Trainer**. In **Clients**, tap **Add client** and copy the invite.
4. On a second device, or after signing out, create a **Client** account. Tap **I have a code** and paste the invite.

To see the screens without an API, open the Widgetbook catalogue:

```bash
flutter run -t lib/widgetbook.dart
```

## Settings

Pass these with `--dart-define=NAME=value`. No value belongs in the repository.

| Name | What it does |
| --- | --- |
| `API_URL` | Address of the Weekset API. Without it, a development build uses `http://localhost:8080`. A release or pilot build does not start without an `https` address. |
| `APP_ENV` | `development` (default) or `pilot`. |
| `SHOW_CENTER_ROLES` | `true` also shows registration for a manager, a center, and a trainer at a center. |
| `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_SENDER_ID`, `FIREBASE_IOS_APP_ID`, `FIREBASE_ANDROID_APP_ID` | The Firebase project people sign in with. It also sends the push alerts. The app says what is missing when one is empty. |
| `GOOGLE_SERVER_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID` | Turn on **Continue with Google**. |
| `APPLE_SIGN_IN` | `true` turns on **Continue with Apple** on an iPhone. Apple asks for it when Google is on. |
| `FIREBASE_AUTH_EMULATOR` | For example `localhost:9099`. In a development build only. |

## Set up Firebase

Use a project of its own for Weekset. In the [Firebase console](https://console.firebase.google.com):

1. **Authentication > Sign-in method:** turn on **Email/Password**. Turn on **Google**, and **Apple** for iPhones.
2. **Project settings > Your apps:** add an iOS app and an Android app, both `com.weekset.weekset`. For Google on Android, also add the SHA-1 of each signing key.
3. Download `GoogleService-Info.plist` and `google-services.json`. Copy the values into `config/firebase.json`, and leave both files out of the repository:

   | In `config/firebase.json` | Where it is |
   | --- | --- |
   | `FIREBASE_PROJECT_ID`, `FIREBASE_API_KEY`, `FIREBASE_SENDER_ID`, `FIREBASE_IOS_APP_ID` | `PROJECT_ID`, `API_KEY`, `GCM_SENDER_ID`, `GOOGLE_APP_ID` in the plist |
   | `FIREBASE_ANDROID_APP_ID` | `mobilesdk_app_id` in `google-services.json` |
   | `GOOGLE_IOS_CLIENT_ID` | `CLIENT_ID` in the plist |
   | `GOOGLE_SERVER_CLIENT_ID` | the `client_id` with `client_type` 3 in `google-services.json` |

4. For Google or Apple on an iPhone, copy `ios/Flutter/SignIn.xcconfig.example` to `SignIn.xcconfig` and fill it in.
5. Give the API the same `FIREBASE_PROJECT_ID`.

## Find your way around

```text
lib/
  core/         theme, network, secure storage, routing, shared widgets
  features/     one folder per feature: schedule, session_log, solo, balance, …
  l10n/         the words, in English and Bahasa Indonesia
  widgetbook/   sample pages with a fake API
test/           unit and widget tests; test/pages opens every catalogue page
```

| Read | For |
| --- | --- |
| [PRODUCT.md](PRODUCT.md) | Who Weekset serves, what is in and out of scope, the words we use |
| [DESIGN.md](DESIGN.md) | Colors, type, components, and the rules behind them |
| [docs/phase-2-decisions.md](docs/phase-2-decisions.md) | Why the app behaves as it does |
| [AGENTS.md](AGENTS.md) | How to work in this repository, for people and coding assistants |

## Design

Dark only, with one lime accent, made to read at a glance and use with one thumb.

- **The hour is the headline.** On a schedule row, the time is the largest text.
- **Session status is a word and an icon**, never color alone.
- **Every action is at least 48 high.** Text follows the phone's text size.

## Before a pull request

```bash
dart format .
flutter analyze
flutter test
```

- A new screen or shared widget needs a Widgetbook use case in the same change.
- Client and trainer pages are in English and Bahasa Indonesia. Change both files in `lib/l10n`, then run `flutter gen-l10n`. Manager and center pages are in English.

## Android release

- `WEEKSET_KEY_PROPERTIES` names a file outside this repository with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`. Without it the build uses the debug key, which no store accepts.
- The environment variable `ORG_GRADLE_PROJECT_weeksetLinkHost` sets the host of `https` invite links. `weekset://join` always works. A password link opens a page from Firebase.
- Do not run `flutter test` during a release build. Both write the same generated plugin file, and the build can fail.

## License

[MIT](LICENSE)
