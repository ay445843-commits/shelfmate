# ShelfMate

ShelfMate is a Flutter reading tracker that uses Firebase and the Open Library API. Readers can search for books, view details, organize a personal library, rate books, and select a profile picture.

## Features

- Email/password registration and sign-in through Firebase Authentication
- Live Open Library search and book details with typed Dart models
- Loading, empty, offline, timeout, server-error, and retry states for API requests
- Personal reading shelves with real-time Firestore updates
- Profile photo upload through Firebase Storage
- Provider state management, responsive book grids, and animated navigation

## Project structure

```text
lib/
  models/      Book and library entry models
  services/    Firebase and Open Library access
  providers/   Authentication, search, and library state
  screens/     Sign-in, discovery, details, library, and profile
  widgets/     Book cards and shared error states
```

## Firebase setup

The Android app is registered in Firebase project `shelfmate-fc58f`. The generated Firebase client configuration is intentionally excluded from Git. Configure it on your machine with:

```powershell
flutterfire configure --project=shelfmate-fc58f --platforms=android
```

In Firebase Console, enable Email/Password Authentication and create the default Cloud Firestore database in `eur3`. To publish the included Firestore rules from this directory, run:

```powershell
firebase.cmd deploy --only firestore:rules
```

Profile picture uploads use Cloud Storage. Create a Storage bucket and publish its rules with `firebase.cmd deploy --only storage`. Firebase requires the Blaze billing plan for Cloud Storage; charges depend on usage.

## Run the Android app

```powershell
flutter pub get
flutter run
```

For a release APK:

```powershell
flutter build apk --release
```

## Tests

```powershell
flutter test
```
