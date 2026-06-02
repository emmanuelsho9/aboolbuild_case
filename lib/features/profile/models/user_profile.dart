import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.jobTitle = '',
    this.about = '',
    this.photoUrl,
  });

  final String uid;
  final String fullName;
  final String email;
  final String jobTitle;
  final String about;
  final String? photoUrl;

  factory UserProfile.fromAuthAndFirestore({
    required String uid,
    required String? displayName,
    required String? email,
    required String? photoUrl,
    Map<String, dynamic>? data,
  }) {
    final firestoreName = data?['fullName'] as String?;
    final resolvedName =
        firestoreName != null && firestoreName.trim().isNotEmpty
        ? firestoreName.trim()
        : displayName?.trim() ?? '';

    final firestorePhoto = data?['photoUrl'] as String?;
    final resolvedPhoto = firestorePhoto != null && firestorePhoto.isNotEmpty
        ? firestorePhoto
        : photoUrl;

    return UserProfile(
      uid: uid,
      fullName: resolvedName,
      email: email ?? '',
      jobTitle: data?['jobTitle'] as String? ?? '',
      about: data?['about'] as String? ?? '',
      photoUrl: resolvedPhoto,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fullName': fullName,
      'email': email,
      'jobTitle': jobTitle,
      'about': about,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? jobTitle,
    String? about,
    String? photoUrl,
    bool clearPhotoUrl = false,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      jobTitle: jobTitle ?? this.jobTitle,
      about: about ?? this.about,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
    );
  }
}
