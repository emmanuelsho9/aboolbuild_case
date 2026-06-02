# AdoolBuild — PropTech Mobile Assessment

A production-oriented Flutter application for **Adool Construct and Designs Limited**. It implements Firebase authentication, property listing CRUD, and user profile management with a UI aligned to the provided Figma designs.

**Candidate submission:** Mobile Developer (Flutter) technical assessment  
**Stack:** Flutter · Firebase Auth · Cloud Firestore · Firebase Storage · Riverpod

---

## Features

| Area               | Implementation                                                        |
| ------------------ | --------------------------------------------------------------------- |
| **Authentication** | Email/password sign up, login, logout, persisted session              |
| **Property CRUD**  | Create, read (real-time list), update, delete own listings            |
| **Profile**        | Edit name, job title, about; upload profile photo                     |
| **UI**             | Login, sign up, home, edit profile, custom delete confirmation dialog |
| **Feedback**       | Loading indicators, SnackBars, retry on load failure                  |

---

## Screenshots / Demo

Include your 2–3 minute demo video in the submission ZIP or Drive link. Suggested recording flow:

1. Login / sign up
2. Add, edit, and delete a property
3. Edit profile (optional: change photo)
4. Logout

---

## Prerequisites

- Flutter SDK **3.11+** ([install guide](https://docs.flutter.dev/get-started/install))
- Dart **3.11+**
- Xcode (iOS) or Android Studio (Android)
- A Firebase project with **Authentication**, **Firestore**, and **Storage** enabled

---

## Setup Instructions

### 1. Clone / extract the project

```bash
cd adool_build
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. iOS only — install CocoaPods

```bash
cd ios && pod install && cd ..
```

### 4. Firebase configuration

This project uses FlutterFire. Configuration is in `lib/firebase_options.dart` and platform files:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

If setting up a **new** Firebase project:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Enable in [Firebase Console](https://console.firebase.google.com):

1. **Authentication** → Sign-in method → **Email/Password**
2. **Firestore Database** → Create database
3. **Storage** → Get started

### 5. Deploy security rules

Publish the rules from this repository:

- **Firestore:** `firestore.rules`
- **Storage:** `storage.rules`

Firebase Console → Firestore / Storage → **Rules** → paste → **Publish**

### 6. Run the app

```bash
flutter run
```

For a clean rebuild after plugin changes:

```bash
flutter clean && flutter pub get && flutter run
```

---

## Project Structure

```
lib/
├── main.dart                          # App entry, Firebase init, auth routing
├── firebase_options.dart              # Generated Firebase config
├── core/
│   ├── providers/firebase_providers.dart
│   ├── theme/                         # AppColors, AppTheme
│   └── utils/firestore_error_mapper.dart
└── features/
    ├── auth/                          # Login, sign up
    │   ├── controllers/
    │   ├── models/
    │   ├── views/
    │   └── widgets/
    ├── properties/                    # Property CRUD
    │   ├── controllers/
    │   ├── models/
    │   ├── views/
    │   └── widgets/
    ├── profile/                       # Edit profile, photo upload
    │   ├── controllers/
    │   ├── models/
    │   ├── views/
    │   └── widgets/
    └── home/                          # Home screen, drawer
        ├── views/
        └── widgets/
```

Architecture follows **feature-based MVC**:

- **Models** — data classes (`Property`, `UserProfile`, form state)
- **Views** — screens and widgets (UI only)
- **Controllers** — Riverpod `Notifier` classes for business logic and Firebase calls

---

## State Management — Riverpod

This app uses **Riverpod 3** with `flutter_riverpod`. See `CASE_STUDY.md` for the full rationale.

| Provider type      | Usage                                                  |
| ------------------ | ------------------------------------------------------ |
| `StreamProvider`   | Auth state, user profile, property list (real-time)    |
| `NotifierProvider` | Auth, property, and profile controllers (CRUD actions) |
| `Provider`         | Firebase service instances (Auth, Firestore, Storage)  |

---

## Data Model

### Firestore — `properties`

| Field          | Type      | Description                        |
| -------------- | --------- | ---------------------------------- |
| `userId`       | string    | Owner's Firebase UID               |
| `title`        | string    | Listing title                      |
| `description`  | string    | Property description               |
| `price`        | number    | Listing price                      |
| `address`      | string    | Location                           |
| `bedrooms`     | number    | Bedroom count                      |
| `bathrooms`    | number    | Bathroom count                     |
| `areaSqFt`     | number?   | Optional square footage            |
| `propertyType` | string    | house, apartment, land, commercial |
| `createdAt`    | timestamp | Created date                       |
| `updatedAt`    | timestamp | Last updated                       |

### Firestore — `users`

| Field       | Type      | Description       |
| ----------- | --------- | ----------------- |
| `fullName`  | string    | Display name      |
| `email`     | string    | User email        |
| `jobTitle`  | string    | Job title         |
| `about`     | string    | Bio               |
| `photoUrl`  | string?   | Profile photo URL |
| `updatedAt` | timestamp | Last updated      |

### Storage — `profile_photos/{userId}/avatar.jpg`

Profile images uploaded via `image_picker`, stored in Firebase Storage.

---

## Error Handling

- **Authentication errors** — mapped to user-friendly messages in `AuthController`
- **Firestore / Storage errors** — mapped in `firestore_error_mapper.dart`
- **UI feedback** — `SnackBar` for failures; loading spinners on async actions
- **Home screen** — error state with **Retry** button for failed property loads

---

## Dependencies

| Package                         | Purpose                          |
| ------------------------------- | -------------------------------- |
| `firebase_core`                 | Firebase initialization          |
| `firebase_auth`                 | Email/password authentication    |
| `cloud_firestore`               | Property and profile data        |
| `firebase_storage`              | Profile photo uploads            |
| `flutter_riverpod` / `riverpod` | State management                 |
| `image_picker`                  | Gallery / camera photo selection |

---

## Testing the Assessment Requirements

| Requirement       | How to verify                               |
| ----------------- | ------------------------------------------- |
| Sign up           | Create account with name, email, password   |
| Login             | Sign in with existing credentials           |
| Logout            | Drawer → Logout                             |
| Session persisted | Close and reopen app — still signed in      |
| Create property   | FAB → Add Property → Save                   |
| Read properties   | Home list updates in real time              |
| Update property   | Card menu → Edit → Save                     |
| Delete property   | Card menu → Delete → Confirm dialog         |
| UI matches Figma  | Login, sign up, edit profile, delete dialog |

---

## Known Limitations

- Profile photo requires Firebase Storage rules to be published
- After adding native Firebase plugins, a **full rebuild** is required (not hot reload)
- `cloud_functions` is listed in dependencies but not used in the current build

---

## Submission Files

When submitting, include:

1. This source code (exclude `build/`, `.dart_tool/`, `ios/Pods/`)
2. `CASE_STUDY.md` (export to PDF as required)
3. Demo video (MP4, 2–3 minutes)

---

## License

Submitted as part of a technical assessment for Adool Construct and Designs Limited.
