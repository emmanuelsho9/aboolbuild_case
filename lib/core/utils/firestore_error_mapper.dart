import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

String mapFirestoreError(Object error) {
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Firestore permission denied. Enable Firestore in Firebase Console '
            'and update security rules (see firestore.rules in this project).';
      case 'unavailable':
        return 'Firestore is unavailable. Check your internet connection.';
      case 'failed-precondition':
        return 'Firestore is not set up yet. Create a Firestore database in '
            'Firebase Console → Build → Firestore Database.';
      case 'not-found':
        return 'Firestore database not found. Create it in Firebase Console.';
      default:
        return error.message ?? 'Firestore error: ${error.code}';
    }
  }

  final message = error.toString();
  if (message.contains('channel-error')) {
    return 'Firestore native plugin is not connected. Stop the app, run '
        'flutter clean && flutter pub get && flutter run (not hot reload).';
  }

  return message;
}
