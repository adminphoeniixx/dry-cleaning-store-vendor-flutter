# Dry Cleaning Store Vendor

## Firebase setup

Firebase configuration files are intentionally excluded from version control.
Before running the app, install the FlutterFire CLI and generate local
configuration for the Firebase project you are authorised to use:

```sh
dart pub global activate flutterfire_cli
flutterfire configure
```

The command creates these ignored files:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `macos/Runner/GoogleService-Info.plist`

Alternatively, this checkout includes an ignored `firebase_options.dart` that
reads Firebase values from `--dart-define` values. Supply the Firebase project,
sender ID, storage bucket, and the app-specific API key/app ID values when
building. For example:

```sh
flutter run \\
  --dart-define=FIREBASE_PROJECT_ID=your-project-id \\
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=1234567890 \\
  --dart-define=FIREBASE_STORAGE_BUCKET=your-project.firebasestorage.app \\
  --dart-define=FIREBASE_ANDROID_API_KEY=your-rotated-key \\
  --dart-define=FIREBASE_ANDROID_APP_ID=your-android-app-id
```

If this repository was previously public, rotate the exposed Google API keys
in Google Cloud Console, restrict each replacement key to the intended app and
APIs, then regenerate these files.
