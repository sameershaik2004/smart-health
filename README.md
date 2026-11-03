# SmartHealth

## AI workout plans

Workout-plan generation currently defaults to local plan building. To enable Groq-generated drafts, configure and deploy the authenticated Cloudflare Worker in `groq-worker/README.md`, then build Android with `GROQ_WORKER_URL` and `USE_LOCAL_WORKOUT_PREVIEW=false`. The Groq API key belongs only in the Worker secret store. No API calls or deployments are made by default. The existing Firebase project can stay on the Spark plan.

SmartHealth is a Flutter fitness app for beginner and returning gym users. It currently supports Google sign-in, profile onboarding, body measurements, workout setup, equipment selection, and goal/safety preferences.

## Current app flow

1. Animated splash screen and welcome/sign-in.
2. Google sign-in through Firebase Authentication.
3. New users enter name, date of birth, and gender.
4. Users enter body measurements; they can review or edit them later.
5. Users choose gym or home, training days, and available equipment.
6. Equipment selections are saved and draft progress is restored if setup is interrupted.
7. Users choose a fitness goal and share optional health/accessibility adaptations.

## Run locally

Requirements: Flutter/Dart, Android Studio, Android SDK, and an Android emulator or device.

```powershell
flutter pub get
flutter run
```

At the last setup, the developer reported Flutter stable 3.47.8 and Android SDK 36.

## Firebase

The app uses Firebase Authentication (Google) and Cloud Firestore. Firebase client configuration files are included for the existing Firebase project. A new developer/account needs access to that Firebase project and must register their Android signing fingerprints for Google sign-in.

Firestore user records are stored at `users/{uid}`. Profile, measurement, workout setup/draft, and training profile fields are written by `ProfileRepository`.

No Firestore security rules file is present in this project snapshot. Export the rules from Firebase Console into `firestore.rules`, review that users can access only their own records, and keep the rules under version control before release.

## Key code

- `lib/main.dart`: Firebase initialization and app root.
- `lib/screens/splash_screen.dart`, `lib/screens/welcome_screen.dart`: entry and sign-in flow.
- `lib/features/auth/`: Google sign-in and authentication gate.
- `lib/screens/profile_setup_screen.dart`: basic profile onboarding.
- `lib/screens/measurement_setup_screen.dart`: measurement entry and editing.
- `lib/features/profile/data/profile_repository.dart`: Firestore profile persistence.
- `lib/features/workout_setup/`: workout setup, equipment catalogue, goals, and safety preferences.
- `assets/images/`: app illustrations and equipment catalogue art.

## Not implemented yet

Workout-plan generation, nutrition/calorie planning, meal logging and image analysis, workout tracking, camera-based form coaching, soreness/injury-risk workflows, and a complete progress dashboard remain future work.

## Play Store readiness

This is a development snapshot, not a release-ready Play Store build. The Android application ID is still `com.example.smart_health`, and the release build currently uses the debug signing configuration. Set a unique package ID, configure release signing, add and test Firestore rules, and complete privacy, account-deletion, Data safety, and Health apps disclosures before publishing.

For transfer to a new Codex account, start with `CODEX_HANDOFF.md`.
