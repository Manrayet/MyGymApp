# Android release

Commands are for PowerShell, from the project root.

## 1. Clean up (once)

```powershell
Remove-Item lib\features\shell\presentation\placeholder_tab.dart -ErrorAction SilentlyContinue
Get-ChildItem lib -Recurse -Force -Filter .gitkeep | Remove-Item
Get-ChildItem lib -Recurse -Include app_page_transitions.dart,transition_lab_screen.dart | Remove-Item
Remove-Item ANDROID_SETUP.md -ErrorAction SilentlyContinue   # only after it has been applied
flutter pub remove fl_chart                                   # never imported
```

## 2. Version

In `pubspec.yaml` set `version: 1.0.0+1`, and set the same `1.0.0` in
`lib/core/constants/app_constants.dart`. Put your real `repositoryUrl` there
too. Increase the number after `+` for every new release.

## 3. Application id

In `android/app/build.gradle.kts`, `applicationId` must not start with
`com.example`. Use something like `io.github.<user>.mygymapp`. Change only
`applicationId`, not `namespace`.

Android treats a new id as a different app: export your data first.

## 4. Icon

```powershell
dart run flutter_launcher_icons
```

## 5. Signing key

Without your own key the release APK is signed with the debug key: fine for a
local test, not for distribution.

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v `
  -keystore "$env:USERPROFILE\upload-keystore.jks" -storetype JKS `
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (ignored by git, use forward slashes):

```properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=upload
storeFile=C:/Users/YOUR_USER/upload-keystore.jks
```

In `android/app/build.gradle.kts`:

```kotlin
// At the top of the file
import java.io.FileInputStream
import java.util.Properties

// Before android { }
val keystoreProperties = Properties()
val keystoreFile = rootProject.file("key.properties")
if (keystoreFile.exists()) keystoreProperties.load(FileInputStream(keystoreFile))

// Inside android { }, replacing the existing buildTypes block
signingConfigs {
    create("release") {
        keyAlias = keystoreProperties["keyAlias"] as String?
        keyPassword = keystoreProperties["keyPassword"] as String?
        storeFile = keystoreProperties["storeFile"]?.let { file(it) }
        storePassword = keystoreProperties["storePassword"] as String?
    }
}
buildTypes {
    release {
        signingConfig = signingConfigs.getByName(
            if (keystoreFile.exists()) "release" else "debug"
        )
    }
}
```

Back up the keystore and passwords: without them you cannot publish updates.

## 6. Check the configuration

```powershell
python tool\check_release.py --fix
```

`--fix` sets the app name to `MyGymApp` in the manifest and in any
`strings.xml`. Fix every `FAIL` before building.

## 7. Build

```powershell
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release
```

Output: `build\app\outputs\flutter-apk\app-release.apk`

Smaller files, one per processor type:

```powershell
flutter build apk --release --split-per-abi
```

Output in the same folder:

- `app-arm64-v8a-release.apk` (almost all current phones)
- `app-armeabi-v7a-release.apk` (older phones)
- `app-x86_64-release.apk` (emulators)

For Google Play build a bundle instead: `flutter build appbundle --release`
(`build\app\outputs\bundle\release\app-release.aab`).

## 8. Verify the APK

```powershell
$aapt = (Get-ChildItem "$env:LOCALAPPDATA\Android\Sdk\build-tools" -Recurse -Filter aapt.exe |
  Sort-Object FullName | Select-Object -Last 1).FullName
& $aapt dump badging build\app\outputs\flutter-apk\app-release.apk
flutter install --release
```

Check `package: name`, `versionName`, `application-label:'MyGymApp'` and the
permissions:

| Permission | Why |
|---|---|
| `POST_NOTIFICATIONS` | timer notifications |
| `VIBRATE` | end of timer vibration |
| `USE_EXACT_ALARM`, `SCHEDULE_EXACT_ALARM` | exact end of countdown |

Libraries may add a few harmless ones. `INTERNET` should not be needed.
Google Play restricts `USE_EXACT_ALARM` to apps whose core function includes
timers or alarms: be ready to declare it.

On a real phone, with the release build, test: notification icons and layout,
their buttons with the app closed, the end alarm with the screen locked,
photo picking, export and import.

## 9. Before making the repository public

```powershell
git rm -r --cached build .dart_tool .idea 2>$null
git status
git log --all --oneline -- "*.jks" "*.keystore" "android/key.properties"
```

The last command must print nothing. If it does not, the key is in the
history: create a new key and clean the history before publishing.
