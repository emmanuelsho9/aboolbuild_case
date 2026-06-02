import 'dart:io';

import 'package:adool_build/core/providers/firebase_providers.dart';
import 'package:adool_build/core/utils/firestore_error_mapper.dart';
import 'package:adool_build/features/profile/models/profile_form_state.dart';
import 'package:adool_build/features/profile/models/user_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

const _usersCollection = 'users';

final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final authAsync = ref.watch(authStateChangesProvider);

  return authAsync.when(
    data: (user) {
      if (user == null) {
        return Stream.value(null);
      }

      UserProfile profileFromSources(Map<String, dynamic>? data) {
        final currentUser = ref.read(firebaseAuthProvider).currentUser;
        return UserProfile.fromAuthAndFirestore(
          uid: user.uid,
          displayName: currentUser?.displayName ?? user.displayName,
          email: currentUser?.email ?? user.email,
          photoUrl: currentUser?.photoURL ?? user.photoURL,
          data: data,
        );
      }

      return ref
          .read(firestoreProvider)
          .collection(_usersCollection)
          .doc(user.uid)
          .snapshots()
          .map((doc) => profileFromSources(doc.data()));
    },
    loading: () => Stream.value(null),
    error: (_, _) => Stream.value(null),
  );
});

class ProfileController extends Notifier<ProfileFormState> {
  FirebaseAuth get _auth => ref.read(firebaseAuthProvider);
  FirebaseStorage get _storage => ref.read(firebaseStorageProvider);

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      ref.read(firestoreProvider).collection(_usersCollection).doc(uid);

  @override
  ProfileFormState build() => const ProfileFormState();

  Future<bool> uploadProfilePhoto(XFile imageFile) async {
    final user = _auth.currentUser;
    if (user == null) {
      state = state.copyWith(
        errorMessage: 'You must be signed in to update your photo.',
      );
      return false;
    }

    state = state.copyWith(isUploadingPhoto: true, clearError: true);

    try {
      final storageRef = _storage.ref().child(
        'profile_photos/${user.uid}/avatar.jpg',
      );

      await storageRef.putFile(
        File(imageFile.path),
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final downloadUrl = await storageRef.getDownloadURL();

      await user.updatePhotoURL(downloadUrl);
      await _userDoc(user.uid).set({
        'photoUrl': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await user.reload();

      state = state.copyWith(isUploadingPhoto: false);
      return true;
    } on FirebaseException catch (e) {
      state = state.copyWith(
        isUploadingPhoto: false,
        errorMessage: mapFirestoreError(e),
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isUploadingPhoto: false,
        errorMessage: mapFirestoreError(e),
      );
      return false;
    }
  }

  Future<bool> updateProfile({
    required String fullName,
    required String jobTitle,
    required String about,
    String? photoUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      state = state.copyWith(
        errorMessage: 'You must be signed in to update your profile.',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final existingDoc = await _userDoc(user.uid).get();
      final existingPhoto =
          photoUrl ??
          existingDoc.data()?['photoUrl'] as String? ??
          user.photoURL;

      final profile = UserProfile(
        uid: user.uid,
        fullName: fullName.trim(),
        email: user.email ?? '',
        jobTitle: jobTitle.trim(),
        about: about.trim(),
        photoUrl: existingPhoto,
      );

      await user.updateDisplayName(profile.fullName);
      await _userDoc(
        user.uid,
      ).set(profile.toFirestore(), SetOptions(merge: true));
      await user.reload();

      state = state.copyWith(isLoading: false);
      return true;
    } on FirebaseException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: mapFirestoreError(e),
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: mapFirestoreError(e),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final profileControllerProvider =
    NotifierProvider<ProfileController, ProfileFormState>(
      ProfileController.new,
    );
