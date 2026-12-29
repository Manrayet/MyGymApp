# Android setup for timer notifications

## 1. Packages
    flutter pub add flutter_local_notifications timezone wakelock_plus vibration

## 2. android/app/src/main/AndroidManifest.xml

Inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"
    android:maxSdkVersion="32" />
```

Inside `<application>`:

```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ActionBroadcastReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED" />
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON" />
    </intent-filter>
</receiver>
```

## 3. android/app/build.gradle.kts

Merge into the existing blocks:

```kotlin
android {
    compileSdk = 37

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

## 4. Remove the old compileSdk workaround

If `android/build.gradle.kts` still has the `afterEvaluate { ... compileSdkVersion(36) }`
block, DELETE it: it would force the plugins back to 36.

## 5. If Gradle complains about versions

The notification plugin needs Android Gradle Plugin 9.1.1 or later
(`android/settings.gradle.kts`). AGP 9.1 in turn may ask for a newer Gradle:
use the version named in the error in `android/gradle/wrapper/gradle-wrapper.properties`.
