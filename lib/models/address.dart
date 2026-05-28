import 'package:cloud_firestore/cloud_firestore.dart';

class Address {
  final String id;
  final String userId;
  final String label;
  final String street;
  final String city;
  final String state;
  final String zip;
  final String country;
  final bool isDefault;

  const Address({
    required this.id,
    required this.userId,
    required this.label,
    required this.street,
    required this.city,
    required this.state,
    this.zip = '',
    this.country = 'US',
    this.isDefault = false,
  });

  factory Address.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Address(
      id: doc.id,
      userId: data['userId'] ?? '',
      label: data['label'] ?? '',
      street: data['street'] ?? '',
      city: data['city'] ?? '',
      state: data['state'] ?? '',
      zip: data['zip'] ?? '',
      country: data['country'] ?? 'US',
      isDefault: data['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'label': label,
      'street': street,
      'city': city,
      'state': state,
      'zip': zip,
      'country': country,
      'isDefault': isDefault,
    };
  }

  Address copyWith({
    String? id,
    String? userId,
    String? label,
    String? street,
    String? city,
    String? state,
    String? zip,
    String? country,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      label: label ?? this.label,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      zip: zip ?? this.zip,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  String get formatted => '$street, $city, $state $zip';
}
