# Work Finder – Flutter Android starter

This is a starter MVP for the Work Finder app.

## Included
- English / Telugu language toggle for key screens
- Customer home screen and skill-category filters
- Search by worker name, skill, city, or state
- Worker registration form
- Sample worker cards
- Direct phone and WhatsApp launch actions

## Important demo limitations
- The sample workers are fictional demo data.
- New registrations are kept only in app memory and disappear when the app restarts.
- There is no Firebase backend, OTP verification, map search, admin dashboard, or ad integration yet.
- Do not publish this demo as a production service until persistent storage, consent, security, reporting/blocking, and privacy disclosures are implemented.

## Run on a computer with Flutter installed
1. Install Flutter SDK and Android Studio.
2. Extract this ZIP.
3. Open a terminal in the `work_finder` folder.
4. Run:
   ```bash
   flutter pub get
   flutter run
   ```
5. To build an Android APK:
   ```bash
   flutter build apk --release
   ```
   APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Next production steps
1. Create a Firebase project and add Android app package configuration.
2. Add Firebase Authentication with phone OTP.
3. Add Cloud Firestore worker profiles and Firebase Storage profile photos.
4. Add location permission and state/district/city filters.
5. Add admin moderation, user reporting/blocking, and worker consent for public contact details.
6. Add AdMob only after the app has a stable user base and a privacy/consent flow.
7. Test on real Android devices before Play Store release.

## Build from an Android phone using GitHub Actions

This repository includes `.github/workflows/build-android.yml`.
After uploading the project files to a GitHub repository:
1. Open the repository in Chrome.
2. Select the **Actions** tab.
3. Open **Build Work Finder Android APK**.
4. Tap **Run workflow** (or push to `main` to trigger it).
5. Wait for the workflow to finish successfully.
6. Open the completed workflow run and download the `work-finder-test-apk` artifact.
7. Extract the downloaded artifact ZIP on your phone to get `app-release.apk`.

This creates a test APK, not a Play Store-ready signed release. Production signing,
Firebase configuration, privacy disclosures and testing are still required.
