import 'package:cloud_firestore/cloud_firestore.dart';

enum PropertyType { house, apartment, land, commercial }

extension PropertyTypeX on PropertyType {
  String get label {
    switch (this) {
      case PropertyType.house:
        return 'House';
      case PropertyType.apartment:
        return 'Apartment';
      case PropertyType.land:
        return 'Land';
      case PropertyType.commercial:
        return 'Commercial';
    }
  }

  static PropertyType fromString(String value) {
    return PropertyType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => PropertyType.house,
    );
  }
}

class Property {
  const Property({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.price,
    required this.address,
    required this.bedrooms,
    required this.bathrooms,
    required this.propertyType,
    required this.createdAt,
    required this.updatedAt,
    this.areaSqFt,
  });

  final String id;
  final String userId;
  final String title;
  final String description;
  final double price;
  final String address;
  final int bedrooms;
  final int bathrooms;
  final double? areaSqFt;
  final PropertyType propertyType;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Property.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Property(
      id: doc.id,
      userId: data['userId'] as String,
      title: data['title'] as String,
      description: data['description'] as String,
      price: (data['price'] as num).toDouble(),
      address: data['address'] as String,
      bedrooms: data['bedrooms'] as int,
      bathrooms: data['bathrooms'] as int,
      areaSqFt: data['areaSqFt'] != null
          ? (data['areaSqFt'] as num).toDouble()
          : null,
      propertyType: PropertyTypeX.fromString(data['propertyType'] as String),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'price': price,
      'address': address,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      if (areaSqFt != null) 'areaSqFt': areaSqFt,
      'propertyType': propertyType.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Property copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    double? price,
    String? address,
    int? bedrooms,
    int? bathrooms,
    double? areaSqFt,
    PropertyType? propertyType,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearAreaSqFt = false,
  }) {
    return Property(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      address: address ?? this.address,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      areaSqFt: clearAreaSqFt ? null : (areaSqFt ?? this.areaSqFt),
      propertyType: propertyType ?? this.propertyType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
