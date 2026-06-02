# Mobile Developer Assessment — Case Study

**App name:** AdoolBuild  
**Platform:** Flutter (iOS & Android)  
**Assessment:** Production-Grade CRUD Mobile App with Authentication  
**Organization:** Adool Construct and Designs Limited

> **Note for submission:** Export this document to PDF (Word → Save as PDF, Google Docs → Download as PDF, or VS Code Markdown PDF extension) and include it in your submission ZIP or Drive folder.

---

## 1. Executive Summary

AdoolBuild is a PropTech-oriented mobile application that allows authenticated users to manage property listings they wish to sell. The app implements the full assessment scope: **user authentication** (sign up, login, logout with session persistence), **CRUD operations** on a Firestore-backed resource (properties), **production-minded code structure**, **error handling**, **loading states**, and a **UI aligned to the provided Figma designs**.

The backend is **Firebase** (Authentication, Cloud Firestore, Firebase Storage). State is managed with **Riverpod 3** using a feature-based **MVC** pattern with dedicated controllers for auth, properties, and profile logic.

---

## 2. Problem Statement & Solution

### Problem

Property owners need a simple mobile tool to list, manage, and update properties for sale, with secure per-user data access and a polished interface suitable for a professional PropTech product.

### Solution

A Flutter app where:

1. Users register and authenticate via email/password.
2. Authenticated users create and manage their own property listings.
3. Users maintain a profile (name, job title, about, photo).
4. All data is scoped to the signed-in user via Firebase security rules.

This directly maps to Adool Construct and Designs' domain (construction / property) while satisfying every minimum assessment requirement.

---

## 3. Architecture Overview

### 3.1 Feature-Based MVC

The codebase is organised by **feature**, not by technical layer at the root level. Each feature contains its own models, controllers, views, and widgets.

```
features/
  auth/       → Authentication screens and AuthController
  properties/ → Property CRUD and PropertyController
  profile/    → Edit profile and ProfileController
  home/       → Home screen and navigation drawer
core/         → Shared theme, Firebase providers, utilities
```

**Models** define data shape (`Property`, `UserProfile`, form state classes).  
**Views** are screens and composable widgets — they render UI and delegate actions to controllers.  
**Controllers** are Riverpod `Notifier` classes that call Firebase APIs, update state, and expose results to the UI.

This separation keeps screens readable, makes business logic testable in isolation, and scales cleanly if new features (e.g. messaging, favourites) are added later.

### 3.2 Application Flow

```
main.dart
  └── Firebase.initializeApp()
  └── ProviderScope
        └── MaterialApp
              └── authStateChangesProvider
                    ├── User signed in  → HomeScreen (property list)
                    └── User signed out → LoginScreen
```

Property data flows through a real-time Firestore stream filtered by `userId`. Profile data combines Firebase Auth fields with a Firestore `users/{uid}` document for extended fields.

### 3.3 Why Firebase?

| Service          | Role                                                               |
| ---------------- | ------------------------------------------------------------------ |
| Firebase Auth    | Email/password auth, session persistence, display name & photo URL |
| Cloud Firestore  | Property listings and extended user profile documents              |
| Firebase Storage | Profile photo uploads                                              |

Firebase was chosen because it provides authentication, a real-time NoSQL database, and file storage in one ecosystem — reducing backend setup time while remaining suitable for production PropTech MVPs and prototypes. For a larger production deployment, the same Flutter client patterns could target a custom REST or GraphQL API with minimal view-layer changes if controllers remain the integration boundary.

---

## 4. State Management — Why Riverpod?

### Choice: Riverpod 3 (with flutter_riverpod)

Other options considered: **Provider**, **Bloc**, **GetX**.

| Criterion           | Riverpod                                                                |
| ------------------- | ----------------------------------------------------------------------- |
| **Testability**     | Providers are plain Dart; easy to override in tests                     |
| **Async / streams** | `StreamProvider` fits Firestore snapshots and auth state naturally      |
| **Boilerplate**     | Less ceremony than Bloc for this app size                               |
| **Type safety**     | Compile-time provider references; fewer runtime lookup errors           |
| **Scoping**         | `ProviderScope` at root; no context dependency for reads in controllers |

### Provider layout

```dart
// Service singletons
firebaseAuthProvider, firestoreProvider, firebaseStorageProvider

// Reactive streams
authStateChangesProvider    → User? (session)
userPropertiesProvider      → List<Property> (real-time)
userProfileProvider         → UserProfile? (real-time)

// Action controllers
authControllerProvider      → signIn, signUp, signOut, resetPassword
propertyControllerProvider  → add, update, delete property
profileControllerProvider   → updateProfile, uploadProfilePhoto
```

Controllers hold **transient UI state** (loading flags, error messages). Persistent data lives in Firebase; the UI reacts via stream providers.

### Why not Bloc or GetX?

- **Bloc** excels in large teams with strict event/state contracts, but adds significant boilerplate for a focused CRUD assessment scope.
- **GetX** offers speed of development but couples routing, state, and DI in ways that can hinder long-term maintainability in enterprise codebases.
- **Riverpod** strikes a balance: explicit data flow, good async support, and alignment with modern Flutter community practice.

---

## 5. CRUD Implementation — Properties

### Create

User taps **Add Property** → `PropertyFormScreen` validates input → `PropertyController.addProperty()` writes a new document to `properties` with `userId`, timestamps, and field data.

### Read

`userPropertiesProvider` listens to:

```dart
firestore.collection('properties')
  .where('userId', isEqualTo: currentUser.uid)
  .snapshots()
```

Results are sorted client-side by `updatedAt` descending. An empty collection returns an empty list immediately — no error.

### Update

User selects **Edit** on a property card → form pre-filled → `PropertyController.updateProperty()` updates the Firestore document.

### Delete

User selects **Delete** → custom confirmation dialog (Figma-aligned design) → `PropertyController.deleteProperty()` removes the document.

All operations verify the user is authenticated and scope data by `userId` in both application logic and security rules.

---

## 6. Authentication Implementation

| Feature             | Implementation                                                               |
| ------------------- | ---------------------------------------------------------------------------- |
| Sign up             | `createUserWithEmailAndPassword`, set display name, create `users/{uid}` doc |
| Login               | `signInWithEmailAndPassword`                                                 |
| Logout              | `signOut()`                                                                  |
| Session persistence | Firebase Auth SDK persists token locally; `authStateChanges` drives routing  |
| Forgot password     | `sendPasswordResetEmail` from login screen                                   |

On successful sign up, the user's name is stored in both **Firebase Auth** (`displayName`) and **Firestore** (`users.fullName`) so the edit profile screen can load it reliably.

---

## 7. Error Handling Strategy

### Principle

Never fail silently. Every user-facing async operation either succeeds with feedback or fails with a clear, actionable message.

### Authentication errors

`AuthController` maps Firebase error codes (`wrong-password`, `email-already-in-use`, `weak-password`, etc.) to plain-language strings shown via SnackBar.

### Firestore / Storage errors

`mapFirestoreError()` in `lib/core/utils/firestore_error_mapper.dart` handles:

- `permission-denied` → prompts to check Firebase rules
- `unavailable` → network issue
- `failed-precondition` / `not-found` → Firestore not set up
- `channel-error` → native plugin not linked (full rebuild required)

### Stream failures

The home screen property list shows an error panel with the mapped message and a **Retry** button that invalidates `userPropertiesProvider`.

### Validation

Form-level validation on login, sign up, property form, and edit profile prevents invalid data from reaching Firebase (empty fields, password length, password confirmation match, numeric fields).

---

## 8. UI / UX & Figma Adherence

The assessment provided Figma references for key screens. Implementation highlights:

| Screen          | Design elements replicated                                                               |
| --------------- | ---------------------------------------------------------------------------------------- |
| Login           | Purple accent `#5D5CDE`, rounded inputs, logo icon, forgot password link, sign up footer |
| Sign up         | Same visual language; name, email, password, confirm password                            |
| Edit profile    | Avatar with camera button, full name, email, job title, about, update button             |
| Delete property | Warning icon, centred title/message, Cancel (grey) + Delete (red) buttons                |

Shared components (`AuthTextField`, `AuthPrimaryButton`, `AuthHeader`, `ProfileAvatar`) enforce consistent spacing, typography, and colours via `AppColors` and `AppTheme`.

Loading indicators appear during auth actions, property save/delete, profile update, and photo upload. Success and failure SnackBars confirm outcomes to the user.

---

## 9. Security

### Firestore rules (`firestore.rules`)

- **`properties`**: Users may only read, create, update, or delete documents where `userId` matches their auth UID.
- **`users`**: Users may only read/write their own document (`users/{userId}`).

### Storage rules (`storage.rules`)

- **`profile_photos/{userId}/`**: Any authenticated user may read; only the owner may write to their folder.

These rules enforce server-side isolation even if the client is modified.

---

## 10. Production-Grade Considerations

### What was done well for this assessment

- Clear feature/module boundaries
- Consistent error mapping and user feedback
- Real-time data with Firestore streams
- Security rules for multi-tenant data
- Reusable UI components aligned to design system colours

### What I would add for a full production release

1. **Automated testing** — unit tests for controllers and mappers; widget tests for forms and dialogs; integration tests for auth + CRUD flows.
2. **CI/CD** — GitHub Actions running `flutter analyze`, tests, and build on every PR.
3. **Environment separation** — Flutter flavors for dev/staging/prod Firebase projects.
4. **Offline support** — Firestore offline persistence and optimistic UI updates.
5. **Pagination** — for large property lists (`limit` + cursor-based queries).
6. **Analytics & crash reporting** — Firebase Analytics, Crashlytics.
7. **Accessibility** — semantic labels, contrast audit, screen reader testing.
8. **Input sanitisation** — server-side validation via Cloud Functions for critical fields.
9. **Image optimisation** — compress uploads; generate thumbnails.
10. **Remove unused dependencies** — e.g. `cloud_functions` is not used in the current build.

---

## 11. Trade-offs & Known Limitations

1. **Client-side sort** — Properties are sorted by `updatedAt` in Dart rather than Firestore `orderBy`, avoiding composite index setup during development. Production could add an index for server-side ordering at scale.
2. **No offline queue** — If the network fails mid-write, the user sees an error and must retry manually.
3. **Email immutability** — Email is read-only on the profile screen; changing email would require Firebase re-authentication flow.
4. **Single photo** — Profile supports one avatar image, overwritten on each upload.
5. **Platform rebuild** — Native Firebase plugins require a full app restart after installation; hot reload is insufficient.

---

## 12. How to Run & Verify (Reviewer Guide)

1. Install Flutter 3.11+, run `flutter pub get`.
2. iOS: `cd ios && pod install`.
3. Enable Firebase Auth (Email), Firestore, and Storage.
4. Publish `firestore.rules` and `storage.rules`.
5. Run `flutter run`.
6. Sign up → add a property → edit → delete → edit profile → logout.

See `README.md` for detailed setup instructions.

---

## 13. Conclusion

AdoolBuild demonstrates a complete, assessable Flutter application with authentication, CRUD, structured architecture, Riverpod state management, Firebase backend integration, error handling, and UI fidelity to the supplied designs. The codebase is organised for maintainability and documents a clear path toward full production hardening through testing, CI/CD, and enhanced offline and security practices.

---

**Submitted by:** [Your Full Name]  
**Date:** [Submission Date]  
**Contact:** [Your Email / Phone]
