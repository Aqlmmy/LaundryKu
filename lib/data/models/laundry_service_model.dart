import 'package:flutter/material.dart';

/// Model data layanan laundry untuk katalog pelanggan dan manajemen Owner.
class LaundryServiceModel {
  const LaundryServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerKg,
    required this.estimatedDuration,
    required this.icon,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String description;
  final int pricePerKg;
  final String estimatedDuration;
  final IconData icon;
  final bool isActive;

  LaundryServiceModel copyWith({
    String? id,
    String? name,
    String? description,
    int? pricePerKg,
    String? estimatedDuration,
    IconData? icon,
    bool? isActive,
  }) {
    return LaundryServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      icon: icon ?? this.icon,
      isActive: isActive ?? this.isActive,
    );
  }
}
