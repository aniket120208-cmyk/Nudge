# Nudge — Submission Notes

**Candidate:** [Your Name]  
**Project:** Nudge — offline-first feedback collection app  
**Stack:** Flutter · Dart · Firebase Auth · BLoC · SQLite · get_it · MediaStore

## 1. What the app does

Nudge turns an Android phone into a shared feedback station. The device owner signs in
with Google, then hands the phone to a participant. The participant completes three steps:
their details, a description of the issue, and optional screenshots or video. Everything is
stored on the device. The owner exports all feedback to a CSV file in `Downloads/Nudge`
after verifying with a fingerprint or the device screen lock. No feedback data is uploaded.

## 2. Assignment coverage

| Requirement | Implementation |
|---|---|
| Google Sign-In | Firebase Authentication with `google_sign_in`; the session persists across restarts |
| Five screens | Login → User Details → Bug Description → Media Collection → Thank You |
| Thank You redirect | Three-second animated countdown, resets the form and returns to User Details |
| BLoC architecture | `AuthBloc`, `FeedbackFormBloc`, `ExportBloc`, `RedirectCubit`; widgets only dispatch events and render state |
| Local database | SQLite through `DatabaseService`; `feedback` and `feedback_media` tables, foreign-key cascade, transactional insert |
| Dependency injection | `get_it` service locator for DB, auth, media, device, biometric and export services |
| Media handling | Camera, gallery and video; 25 MB per file, six files per report |
| Scoped storage | Media and CSV saved to public `Downloads/Nudge` through MediaStore |
| Export protection | `local_auth` gate before every export, with device-credential fallback |
| CSV columns | `Device Owner`, `User Details`, `Bug/Issue`, `User Device`, `Description and Media Links` |
| Visual polish | Custom brand mark, animated splash, light/dark/system themes, staggered transitions |

## 3. Design choices

**Offline-first by default.** Feedback is the sensitive part of this product, so it never
leaves the device. SQLite is the source of truth; Firebase is used only to authenticate the
owner. This keeps the app useful without connectivity and avoids building a backend the
assignment does not need.

**One form, one state owner.** The three input screens share a single `FeedbackFormBloc`.
Input is validated per step and preserved when the participant navigates back. A reset token
clears the text controllers after submission without recreating the whole form. This avoids
duplicated state and makes the flow predictable.

**Thin widgets, explicit services.** Screens dispatch events and render states. Platform
details live in services registered with `get_it`: Google/Firebase auth, SQLite access,
MediaStore, device information, biometrics and CSV generation. This keeps blocs testable and
makes platform behaviour easy to replace.

**Storage that survives the app.** Media is copied into the public Downloads folder with
MediaStore, and the row stores the resulting public path. The CSV uses those paths in the
last column, so exported reports still make sense after the app is closed or reinstalled.

**Security at the moment of risk.** The form itself is intentionally frictionless for
participants. The owner-only action, exporting all feedback, is the one gated by biometrics.
The prompt accepts a fingerprint or the device credential and surfaces cancellation and
failure states instead of silently failing.

**A small, consistent design system.** Colours, typography and spacing are centralized.
`AppColors` is brightness-driven, `ThemeController` persists `light`, `dark` or `system` in
SharedPreferences, and system brightness changes are observed live. The same `NudgeGlyph`
geometry is used for the launcher icon, the in-app header and the splash, so the brand stays
consistent at every size.

## 4. Challenges and how they were handled

**Scoped storage across Android versions.** Saving to Downloads behaves differently on
Android 10, 11–12 and 13+. The media service decides between a legacy permission request and
MediaStore, converts picked files into public links, and filters oversized files before they
reach the form. Video files are detected by extension so they get the right tile.

**Biometric prompts need the right host activity.** `local_auth` requires a
`FlutterFragmentActivity` and an AppCompat theme, not the default Flutter activity. The export
flow was built around explicit authentication states (`authenticating`, `exporting`, success,
failure) so a cancelled prompt is a normal, recoverable outcome.

**Sign-in configuration is easy to get subtly wrong.** Google Sign-In depends on the package
name, the registered SHA-1 fingerprint and `google-services.json`. The main manifest also
needs `INTERNET` for release builds, because Flutter only adds it to debug/profile manifests
by default. Both issues were found and fixed during the audit.

**Keeping navigation and form state in sync.** Pushing three routes while keeping one form
alive can leave stale data or stale routes after submission. The thank-you screen clears the
form and pops back to the first route; `StepBackScope` maps the system back gesture to the
previous form step, so the stack and the visible step never disagree.

**Theme changes during a live app.** Colours are read from a global palette, while Flutter
rebuilds themes asynchronously. The palette is updated before listeners are notified, theme
transitions are instant, and platform brightness changes are observed. Light, dark and system
modes were checked on device, including persistence across restarts.

**Brand consistency across generated assets.** The launcher icon, splash and header needed to
look like the same product. The mark was drawn from one geometry definition and exported to
all Android densities, iOS sizes and web icons instead of relying on three unrelated assets.

## 5. What I would improve with more time

- **Enforce owner-only access.** The app is designed around one owner signing in, but it does
  not yet restrict *which* Google account may do so. A first-account lock or an allowlist
  would make the claim enforceable.
- **In-app history.** A list of past reports with search, date filters and delete actions
  would make the owner less dependent on the CSV file.
- **Better media workflow.** Thumbnails, inline video playback, compression before saving and
  cleanup of orphaned files if a database insert fails.
- **Export options.** Share the CSV through the system share sheet, export a date range, and
  move large exports to a background isolate.
- **Hardening.** Encrypt the database, require biometrics when opening the app, and add an
  explicit data-retention policy.
- **Quality gates.** Widget/integration tests for the full flow, a CI pipeline running
  analyze, tests and a release build, and a proper release signing configuration.
- **Polish.** Bundle the Inter/Poppins fonts for true offline rendering, run an accessibility
  audit, add localization, and tune the layout for tablets.

## 6. Verification

- `flutter analyze lib test` — no issues
- `flutter test` — 8 form-validation tests passing
- `flutter build apk --debug --target-platform android-arm64` — builds successfully
- Manual checks on a OnePlus CPH2751 (Android 16): Google sign-in, the five-screen flow, media
  picking, and light/dark/system switching with persistence

## 7. Running the project

```bash
flutter pub get
flutter run
```

The launcher icon, splash, night theme, permissions and Google Services plugin are already
configured. `android/app/google-services.json` is included so the project builds as submitted;
if you rebuild on another machine, register that machine's debug SHA-1 in the Firebase console
so Google Sign-In accepts the build. The signed APK is available from the repository owner on
request.
