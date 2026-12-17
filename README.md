# MyGymApp

Open-source, 100% local workout tracker (Flutter + Riverpod).

## Setup

These files are an overlay: create the Flutter project first, then copy
`pubspec.yaml`, `lib/` and `.gitignore` over it.

```bash
flutter create --project-name mygymapp --org com.yourname .
# copy pubspec.yaml and lib/ from this archive, then:
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter run
```

Data lives in a single JSON file (`mygymapp_data.json`) in the app documents
directory. Weight is stored in kg and height in cm; units are display-only.
