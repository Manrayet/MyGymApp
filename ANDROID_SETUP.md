# Native timer notifications (replaces the flutter_local_notifications setup)

## 1. Remove the old plugin

    flutter pub remove flutter_local_notifications timezone

In `AndroidManifest.xml` delete the three `com.dexterous...` receivers and the
`RECEIVE_BOOT_COMPLETED` permission. In `android/app/build.gradle.kts` you can
remove desugaring (`isCoreLibraryDesugaringEnabled`, `coreLibraryDesugaring`)
and go back to `compileSdk = flutter.compileSdkVersion`.

## 2. AndroidManifest.xml

Inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"
    android:maxSdkVersion="32" />
```

Inside `<application>`:

```xml
<receiver android:name="mygymapp.timer.TimerReceiver" android:exported="false" />
```

## 3. android/app/build.gradle.kts

```kotlin
dependencies {
    implementation("androidx.core:core-ktx:1.15.0")
}
```

## 4. MainActivity.kt

Keep your `package` line and make the class look like this:

```kotlin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import mygymapp.timer.TimerBridge

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        TimerBridge.attach(this, flutterEngine)
    }
}
```

The `kotlin/mygymapp/timer/` folder can stay where it is.
