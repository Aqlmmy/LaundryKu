import 'package:cloud_firestore/cloud_firestore.dart';

/// Role pengguna yang didukung oleh aplikasi LaundryKu.
enum UserRole {
  customer('customer', 'Customer'),
  owner('owner', 'Owner');

  const UserRole(this.value, this.label);

  final String value;
  final String label;

  /// Mengubah string dari Firestore menjadi [UserRole].
  /// Nilai selain 'owner' akan dipetakan secara aman ke [UserRole.customer].
  static UserRole fromString(String? rawRole) {
    final normalized = (rawRole ?? '').trim().toLowerCase();
    if (normalized == UserRole.owner.value) {
      return UserRole.owner;
    }
    return UserRole.customer;
  }
}

/// Model profil pengguna LaundryKu yang disimpan di Cloud Firestore.
class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.phoneNumber,
    required this.role,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String phoneNumber;
  final UserRole role;
  final DateTime createdAt;

  /// Membuat [UserModel] dari Map Firestore atau JSON.
  factory UserModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final rawCreatedAt = map['createdAt'];
    DateTime parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    } else if (rawCreatedAt is String) {
      parsedCreatedAt = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else {
      parsedCreatedAt = DateTime.now();
    }

    return UserModel(
      uid: (map['uid'] as String?)?.trim().isNotEmpty == true
          ? (map['uid'] as String).trim()
          : (documentId ?? ''),
      name: (map['name'] as String?)?.trim() ?? '',
      phoneNumber: (map['phoneNumber'] as String?)?.trim() ?? '',
      role: UserRole.fromString(map['role'] as String?),
      createdAt: parsedCreatedAt,
    );
  }

  /// Mengubah [UserModel] menjadi Map untuk disimpan ke Cloud Firestore.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'phoneNumber': phoneNumber,
      'role': role.value,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? phoneNumber,
    UserRole? role,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
