import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String username;
  final String email;
  final String phone;
  final String photoUrl;
  final DateTime? dob;
  final bool isLuxeMember;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.phone = '',
    this.photoUrl = '',
    this.dob,
    this.isLuxeMember = false,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      photoUrl: data['photoUrl'] ?? '',
      dob: (data['dob'] as Timestamp?)?.toDate(),
      isLuxeMember: data['isLuxeMember'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'username': username,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      if (dob != null) 'dob': Timestamp.fromDate(dob!),
      'isLuxeMember': isLuxeMember,
    };
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? phone,
    String? photoUrl,
    DateTime? dob,
    bool? isLuxeMember,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      dob: dob ?? this.dob,
      isLuxeMember: isLuxeMember ?? this.isLuxeMember,
    );
  }
}
