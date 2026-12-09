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
- Light, dark and system themes selected from the account menu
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
| owner@example.com | Name: Maya Patel \| Email: maya@example.com \| Contact: +1 415 890 2314 | Bug | Google Pixel 8 (Android 15, API 35) | The save button does nothing.<br>Media: Download/Nudge/screenshot.png |

## Setup

The Android, iOS and web platform folders are already configured: launcher icon, splash, permissions, night theme, `FlutterFragmentActivity` and the Google Services plugin are in place.

To point the app at your own Firebase project:

1. Create a Firebase project, add an Android app with package `com.example.nudge`, enable Google under Authentication, register your debug SHA-1 and SHA-256, then replace `android/app/google-services.json`.
2. Run `flutter pub get`.
3. Run `flutter run` on a device with a screen lock; the lock is used to verify the owner before each CSV export.

## Checks

- `flutter analyze lib test`
- `flutter test`

## Submission

- [Design notes (PDF)](docs/Nudge-Submission.pdf)
- [Design notes (Markdown)](SUBMISSION.md)

`android/app/google-services.json` is included so the project builds as submitted. If you
rebuild on another machine, register that machine's debug SHA-1 in the Firebase console so
Google Sign-In accepts the build.
