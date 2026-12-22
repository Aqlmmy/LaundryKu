import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryku/data/models/laundry_service_model.dart';
import 'package:laundryku/data/repositories/service_repository.dart';

void main() {
  group('LaundryServiceModel', () {
    test('fromMap and toMap parse and serialize Firestore-compatible fields',
        () {
      final now = DateTime(2026, 12, 23, 9, 0);
      final model = LaundryServiceModel.fromMap(
        <String, dynamic>{
          'name': 'Cuci Setrika',
          'description': 'Rapi dan wangi',
          'pricePerKg': 8000,
          'estimatedDays': 2,
          'isActive': true,
          'iconKey': 'iron',
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
        },
        documentId: 'srv_1',
      );

      expect(model.id, 'srv_1');
      expect(model.name, 'Cuci Setrika');
      expect(model.pricePerKg, 8000);
      expect(model.estimatedDays, 2);
      expect(model.estimatedDuration, '2 hari');
      expect(model.isActive, isTrue);
      expect(model.icon, Icons.iron_rounded);

      final map = model.toMap();
      expect(map['name'], 'Cuci Setrika');
      expect(map['pricePerKg'], 8000);
      expect(map['estimatedDays'], 2);
      expect(map['isActive'], isTrue);
      expect(map['iconKey'], 'iron');
      expect(map['createdAt'], isA<Timestamp>());
    });
  });

  group('ServiceRepository without Firebase initialization', () {
    test('watchAllServices emits ServiceFailure when unconfigured', () {
      final repo = ServiceRepository();
      expect(
        repo.watchAllServices(),
        emitsError(isA<ServiceFailure>()),
      );
    });

    test('watchActiveServices emits ServiceFailure when unconfigured', () {
      final repo = ServiceRepository();
      expect(
        repo.watchActiveServices(),
        emitsError(isA<ServiceFailure>()),
      );
    });

    test('addService throws ServiceFailure when unconfigured', () {
      final repo = ServiceRepository();
      expect(
        () => repo.addService(
          name: 'Test',
          description: '',
          pricePerKg: 5000,
          estimatedDays: 1,
        ),
        throwsA(isA<ServiceFailure>()),
      );
    });
  });
}
