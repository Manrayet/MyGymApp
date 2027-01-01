# MyGymApp

A minimal, monochrome workout tracker built with Flutter. Everything stays on
your device: no account, no server, no tracking.

## Screenshots

| Home | Workout | Timer |
|---|---|---|
| ![Home](docs/screenshots/home.png) | ![Workout](docs/screenshots/workout.png) | ![Timer](docs/screenshots/timer.png) |

| Statistics | Photo compare | Account |
|---|---|---|
| ![Statistics](docs/screenshots/statistics.png) | ![Compare](docs/screenshots/compare.png) | ![Account](docs/screenshots/account.png) |

## Features

**Schedule**
- Week strip and month calendar, with animated card-to-session transition.
- Checklist sessions, quick editing, long press to reorder exercises.
- Plan copies of a workout up to 3 months ahead. Structural changes (exercises
  added or removed, order, names, title) reach the copies that are neither
  completed nor past. Load, reps, sets and notes stay per workout.
- **Local notes**: private to one workout, never copied, synced or shared.
- **Upcoming** shows the rest of the selected week (Monday to Sunday), plus an
  optional 7, 14 or 28 extra days.
- **Retention**: workouts older than 9 months are deleted at launch. The period
  is configurable (or "forever"), with a "Clean now" action.
- Share a workout as text or JSON.

**Timers**
- Countdown with editable presets, stopwatch, and a rep timer for time under
  tension. The last countdown duration is remembered.
- Android: ongoing notifications with buttons, visible on the lock screen, and
  an end alarm that works with the app closed.
- Screen stays awake only while a timer runs. Custom vibration pattern,
  intensity and length.

**Statistics**
- Body weight and exercise history with charts, BMI, progress photos and a
  side by side comparison you can share.

**Account**
- Profile, light / dark / system theme, kg or lbs, cm or ft / in.
- English, Italian, Spanish, French and German.
- **JSON backup**: export and validated import of all data and settings.

## Architecture

Flutter + Riverpod, organised by feature, with a light `data / domain /
presentation` split.

```
lib/
├── main.dart, app.dart
├── core/          theme, l10n, navigation, shared widgets, platform services
├── shared/        JSON repository, retention, backup validation, photos, share
└── features/
    ├── onboarding/   profile/   settings/   shell/   account/
    ├── home/         schedule/              timer/
    └── records/      stats/
android/app/src/main/kotlin/mygymapp/timer/   native timer notifications
```

- `AppDataNotifier` is the single source of truth: it updates memory first,
  then writes the file.
- The repository writes atomically and keeps a copy of a corrupted file
  before starting over.
- Dart and Kotlin share the running timers through `timer_session.json`.

## Data and privacy

| What | Where (app documents folder) |
|---|---|
| Profile, settings, workouts, records, weights | `mygymapp_data.json` |
| Avatar and progress photos | `photos/` |
| Running timers | `timer_session.json` |

Weight is stored in kg and height in cm. Backups include private notes but
**not** the photo files. Uninstalling the app deletes everything, so export
first.

## Getting started

Requirements: Flutter 3.44 or later, and the Android SDK.

```bash
git clone <your-repository-url>
cd mygymapp
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Use `dart run build_runner watch` while editing models.

```bash
flutter analyze
flutter test
```

Icons are generated from `tool/generate_icons.py` (needs Python and Pillow),
then applied with `dart run flutter_launcher_icons`.

## Release build

See [RELEASE.md](RELEASE.md).

## Platform notes

Android is the supported target. Timer notifications are not implemented on
iOS.

## License

No license file yet. Add one (for example MIT or Apache-2.0) before inviting
others to reuse the code.
