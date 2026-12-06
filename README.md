# Nudge

Offline-first Flutter app for collecting bug reports and feedback on a device. The device owner signs in with Google, hands the phone to users to submit feedback, and exports everything to CSV after biometric verification. Nothing leaves the device.

## Features

- Google Sign-In through Firebase Authentication (device owner only)
- Five-screen flow: Login, User Details, Bug Description, Media Collection, Thank You
- Thank You screen redirects back to User Details automatically for the next entry
- Images and videos attached to each report
- Local SQLite storage behind a dedicated database service
- Fingerprint or device password check before every export
- Media and CSV saved to Downloads/Nudge through MediaStore (scoped storage)
- Animated UI with staggered entrances, page transitions and animated states

## Architecture

- `flutter_bloc`: AuthBloc, FeedbackFormBloc, ExportBloc and RedirectCubit drive every screen
- `get_it`: services (database, auth, media, biometric, export, device) are resolved through the service locator
- `lib/core`: theme, router, shared widgets, DI
- `lib/data`: models and services
- `lib/features`: auth, feedback and export (bloc and presentation)

## CSV format

| Device Owner | User Details | Bug/Issue | User Device | Description and Media Links |
|---|---|---|---|---|

## Setup

1. Generate the platform folders in the project root: `flutter create . --project-name nudge --platforms android`
2. Create a Firebase project, add an Android app, enable Google under Authentication, add your debug SHA-1 and SHA-256, and place `google-services.json` in `android/app/`
3. Add the Google Services Gradle plugin as described in the Firebase console
4. Set `minSdk` to 23 in `android/app/build.gradle`
5. Make `MainActivity` extend `FlutterFragmentActivity` (required by `local_auth`)
6. In `android/app/src/main/res/values/styles.xml` and `values-night/styles.xml`, change the `LaunchTheme` and `NormalTheme` parents to `Theme.AppCompat.Light.NoActionBar`
7. Add to `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="29" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
```

8. Run `flutter pub get` then `flutter run`
