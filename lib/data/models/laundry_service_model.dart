import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Model data layanan laundry untuk katalog pelanggan dan manajemen Owner.
class LaundryServiceModel {
  const LaundryServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerKg,
    required this.estimatedDays,
    this.isActive = true,
    this.iconKey = 'laundry',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final int pricePerKg;
  final int estimatedDays;
  final bool isActive;
  final String iconKey;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Label durasi pengerjaan untuk ditampilkan pada UI.
  String get estimatedDuration => '$estimatedDays hari';

  /// Pemetaan lokal identifier string ke [IconData] agar model kompatibel Firestore.
  IconData get icon {
    switch (iconKey) {
      case 'iron':
        return Icons.iron_rounded;
      case 'express':
        return Icons.flash_on_rounded;
      case 'bed':
        return Icons.bed_rounded;
      case 'laundry':
      default:
        return Icons.local_laundry_service_rounded;
    }
  }

  /// Membuat [LaundryServiceModel] dari dokumen Cloud Firestore.
  factory LaundryServiceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? <String, dynamic>{};
    return LaundryServiceModel.fromMap(data, documentId: doc.id);
  }

  /// Membuat [LaundryServiceModel] dari Map Firestore atau JSON.
  factory LaundryServiceModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final rawPrice = map['pricePerKg'];
    final parsedPrice = rawPrice is int
        ? rawPrice
        : rawPrice is num
            ? rawPrice.toInt()
            : int.tryParse('$rawPrice') ?? 0;

    final rawDays = map['estimatedDays'];
    final parsedDays = rawDays is int
        ? rawDays
        : rawDays is num
            ? rawDays.toInt()
            : int.tryParse('$rawDays') ?? 1;

    return LaundryServiceModel(
      id: (map['id'] as String?)?.trim().isNotEmpty == true
          ? (map['id'] as String).trim()
          : (documentId ?? ''),
      name: (map['name'] as String?)?.trim() ?? '',
      description: (map['description'] as String?)?.trim() ?? '',
      pricePerKg: parsedPrice,
      estimatedDays: parsedDays > 0 ? parsedDays : 1,
      isActive: map['isActive'] is bool ? map['isActive'] as bool : true,
      iconKey: (map['iconKey'] as String?)?.trim().isNotEmpty == true
          ? (map['iconKey'] as String).trim()
          : 'laundry',
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  /// Mengubah [LaundryServiceModel] menjadi Map yang kompatibel dengan Firestore.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'description': description,
      'pricePerKg': pricePerKg,
      'estimatedDays': estimatedDays,
      'isActive': isActive,
      'iconKey': iconKey,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }

  LaundryServiceModel copyWith({
    String? id,
    String? name,
    String? description,
    int? pricePerKg,
    int? estimatedDays,
    bool? isActive,
    String? iconKey,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LaundryServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      estimatedDays: estimatedDays ?? this.estimatedDays,
      isActive: isActive ?? this.isActive,
      iconKey: iconKey ?? this.iconKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
