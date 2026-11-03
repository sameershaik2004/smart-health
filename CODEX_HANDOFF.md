# SmartHealth — Codex Handoff

## What this project is

A solo-founder Flutter Android fitness app focused on beginner onboarding and personalized training. The founder has MuleSoft development experience and is learning Flutter; guide them in small, clear steps and explain where code goes. They have sometimes preferred to paste code themselves and have also explicitly authorized direct project edits in recent work, so follow the latest request each time.

## Current state

- Flutter app under `C:\Users\samee\StudioProjects\smart_health`.
- Firebase project ID: `smarthealth-30d56`.
- Android package/application ID: `com.example.smart_health` (placeholder; must be replaced before Play Store release).
- Firebase Authentication is wired for Google sign-in.
- Cloud Firestore stores profile, measurements, workout setup/draft, and training goal/safety preferences under `users/{uid}`.
- Current onboarding covers splash/welcome, Google sign-in, name/DOB/gender, measurements, gym/home and days-per-week selection, equipment catalogue, goal selection, and optional health/accessibility preferences.
- Goal illustrations are gender-matched for lean muscle, muscle gain, fat loss, and recomposition in `assets/images/goals/`.
- User previously confirmed the sign-in, profile-save, and equipment-save flows worked. The latest goal-card labeling change still needs a fresh emulator check.
- Main app assets include 89 files (~42 MB); a separate source backup under `asset_source_backup/equipment_png/` contains 60 original PNGs (~87 MB).

## Architecture/file map

- `lib/main.dart`: initializes Firebase and opens splash.
- `lib/screens/splash_screen.dart`, `welcome_screen.dart`: intro and Google sign-in entry.
- `lib/features/auth/data/auth_repository.dart`: Google/Firebase authentication.
- `lib/features/auth/presentation/auth_gate.dart`: routes based on auth/profile/onboarding state.
- `lib/screens/profile_setup_screen.dart`: name, date of birth, gender.
- `lib/screens/measurement_setup_screen.dart`: body measurement entry and edit screen.
- `lib/features/profile/data/profile_repository.dart`: Firestore read/write model.
- `lib/features/workout_setup/data/equipment_catalog.dart`: equipment IDs, names, muscle groups, and asset paths.
- `lib/features/workout_setup/presentation/workout_preferences_screen.dart`: workout location, days, equipment selection, autosave draft.
- `lib/features/workout_setup/presentation/training_goal_safety_screen.dart`: goal cards, health factors, access adaptations.
- `assets/images/equipment/` and `assets/images/goals/`: image assets.

## Transfer/Firebase steps

1. Add the new Google account as a member of Firebase project `smarthealth-30d56` in Firebase Console. Codex account access does not grant Firebase access automatically.
2. Keep `firebase.json`, `android/app/google-services.json`, and `lib/firebase_options.dart` aligned with the intended Firebase project. These are client configuration files; do not add Firebase service-account JSON or private signing keys to the archive.
3. Register the new machine's Android debug SHA-1/SHA-256 fingerprints in Firebase for Google sign-in. Rebuild and verify sign-in on the new emulator/device.
4. Firestore security rules are not in this source snapshot. Export them from Firebase Console, add a reviewed `firestore.rules` file, and verify access is limited to each authenticated user's own `users/{uid}` document.
5. Run `flutter pub get`, then `flutter run` from the project root.

## Known gaps / release blockers

- No `.git` repository/history is present in this copy; the transfer archive is a source snapshot.
- No local Firestore rules file is present.
- The existing `test/widget_test.dart` contains old measurement-guide assertions and has not been confirmed against the current flow.
- AI workout generation, nutrition/calorie planning, food image analysis, rep/weight tracking, camera form coaching, soreness workflow, and progress dashboard are not implemented.
- Android ID is a sample `com.example` value and release signing is set to debug in `android/app/build.gradle.kts`.
- Play Store privacy policy, account deletion, Data safety and Health apps declarations, and release signing must be completed before publishing.
- iOS is not confirmed; Android is the tested target.

## Validation note

The developer reported the existing app flows working on their device. In the handoff-preparation session, Flutter/Dart commands stalled before returning analyzer/package-refresh output, so no fresh compile or emulator verification is claimed for the newest goal card changes.

