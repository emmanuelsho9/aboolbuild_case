import 'dart:async';

import 'package:adool_build/core/providers/firebase_providers.dart';
import 'package:adool_build/core/utils/firestore_error_mapper.dart';
import 'package:adool_build/features/properties/models/property.dart';
import 'package:adool_build/features/properties/models/property_form_state.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _propertiesCollection = 'properties';

/// Listens for the signed-in user's properties.
/// An empty collection is valid — Firestore returns [] immediately, not an error.
Stream<List<Property>> _watchUserProperties(Ref ref, String userId) {
  final controller = StreamController<List<Property>>();

  final subscription = ref
      .read(firestoreProvider)
      .collection(_propertiesCollection)
      .where('userId', isEqualTo: userId)
      .snapshots()
      .listen(
        (snapshot) {
          final properties =
              snapshot.docs.map((doc) => Property.fromFirestore(doc)).toList()
                ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

          if (!controller.isClosed) {
            controller.add(properties);
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        },
      );

  ref.onDispose(() async {
    await subscription.cancel();
    await controller.close();
  });

  return controller.stream;
}

final userPropertiesProvider = StreamProvider<List<Property>>((ref) {
  final authAsync = ref.watch(authStateChangesProvider);

  if (authAsync.isLoading) {
    return Stream.value(const <Property>[]);
  }

  if (authAsync.hasError) {
    return Stream.error(authAsync.error!, authAsync.stackTrace);
  }

  final user = authAsync.value;
  if (user == null) {
    return Stream.value(const <Property>[]);
  }

  return _watchUserProperties(ref, user.uid);
});

class PropertyController extends Notifier<PropertyFormState> {
  CollectionReference<Map<String, dynamic>> get _collection =>
      ref.read(firestoreProvider).collection(_propertiesCollection);

  @override
  PropertyFormState build() => const PropertyFormState();

  Future<bool> addProperty({
    required String userId,
    required String title,
    required String description,
    required double price,
    required String address,
    required int bedrooms,
    required int bathrooms,
    required PropertyType propertyType,
    double? areaSqFt,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final now = DateTime.now();
      final property = Property(
        id: '',
        userId: userId,
        title: title.trim(),
        description: description.trim(),
        price: price,
        address: address.trim(),
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        areaSqFt: areaSqFt,
        propertyType: propertyType,
        createdAt: now,
        updatedAt: now,
      );

      await _collection.add(property.toFirestore());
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

  Future<bool> updateProperty({
    required Property property,
    required String title,
    required String description,
    required double price,
    required String address,
    required int bedrooms,
    required int bathrooms,
    required PropertyType propertyType,
    double? areaSqFt,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final updated = property.copyWith(
        title: title.trim(),
        description: description.trim(),
        price: price,
        address: address.trim(),
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        propertyType: propertyType,
        areaSqFt: areaSqFt,
        clearAreaSqFt: areaSqFt == null,
        updatedAt: DateTime.now(),
      );

      await _collection.doc(property.id).update(updated.toFirestore());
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

  Future<bool> deleteProperty(String propertyId) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await _collection.doc(propertyId).delete();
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

final propertyControllerProvider =
    NotifierProvider<PropertyController, PropertyFormState>(
      PropertyController.new,
    );
