import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryku/data/models/user_model.dart';
import 'package:laundryku/data/services/user_profile_service.dart';

void main() {
  group('UserRole.fromString', () {
    test('parses owner and defaults unknown values to customer', () {
      expect(UserRole.fromString('owner'), UserRole.owner);
      expect(UserRole.fromString('OWNER'), UserRole.owner);
      expect(UserRole.fromString('customer'), UserRole.customer);
      expect(UserRole.fromString(null), UserRole.customer);
      expect(UserRole.fromString('admin'), UserRole.customer);
      expect(UserRole.fromString(''), UserRole.customer);
    });
  });

  group('UserModel', () {
    test('fromMap and toMap preserve fields accurately', () {
      final createdAt = DateTime(2026, 12, 23, 10, 30);
      final model = UserModel.fromMap(
        <String, dynamic>{
          'name': 'Budi Santoso',
          'phoneNumber': '+6281234567890',
          'role': 'owner',
          'createdAt': Timestamp.fromDate(createdAt),
        },
        documentId: 'uid_123',
      );

      expect(model.uid, 'uid_123');
      expect(model.name, 'Budi Santoso');
      expect(model.phoneNumber, '+6281234567890');
      expect(model.role, UserRole.owner);
      expect(model.createdAt, createdAt);

      final map = model.toMap();
      expect(map['uid'], 'uid_123');
      expect(map['role'], 'owner');
      expect(map['createdAt'], isA<Timestamp>());
    });
  });

  group('UserProfileService without Firebase initialization', () {
    test('throws UserProfileFailure when Firebase is not initialized',
        () async {
      final service = UserProfileService();
      expect(
        () => service.getOrCreateProfile(
          uid: 'uid_123',
          phoneNumber: '+6281234567890',
        ),
        throwsA(isA<UserProfileFailure>()),
      );
    });
  });
}
