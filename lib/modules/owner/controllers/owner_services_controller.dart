import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/laundry_service_model.dart';
import '../../../data/repositories/service_repository.dart';

/// Controller CRUD Cloud Firestore untuk manajemen layanan Owner (Milestone 06B).
class OwnerServicesController extends GetxController {
  OwnerServicesController({required ServiceRepository serviceRepository})
      : _serviceRepository = serviceRepository;

  final ServiceRepository _serviceRepository;

  final RxList<LaundryServiceModel> services = <LaundryServiceModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOfflineCache = false.obs;

  StreamSubscription<List<LaundryServiceModel>>? _servicesSubscription;

  @override
  void onInit() {
    super.onInit();
    subscribeServices();
  }

  @override
  void onClose() {
    _servicesSubscription?.cancel();
    _servicesSubscription = null;
    super.onClose();
  }

  /// Memulai stream layanan dari Firestore dengan pencegahan listener ganda.
  void subscribeServices() {
    _servicesSubscription?.cancel();
    isLoading.value = true;
    errorMessage.value = '';

    _servicesSubscription = _serviceRepository.watchAllServices().listen(
      (items) {
        services.assignAll(items);
        isLoading.value = false;
        errorMessage.value = '';
        isOfflineCache.value = false;
      },
      onError: (Object error) async {
        final cached = await _serviceRepository.getCachedServices();
        isLoading.value = false;
        if (cached.isNotEmpty) {
          services.assignAll(cached);
          isOfflineCache.value = true;
          errorMessage.value = '';
        } else {
          isOfflineCache.value = false;
          errorMessage.value = error is ServiceFailure
              ? error.message
              : 'Gagal memuat daftar layanan.';
        }
      },
    );
  }

  String? validateServiceForm({
    required String name,
    required String rawPrice,
    required String rawEstimatedDays,
  }) {
    if (name.trim().isEmpty) {
      return 'Nama layanan wajib diisi.';
    }
    final price = int.tryParse(rawPrice.trim());
    if (price == null || price <= 0) {
      return 'Harga per kg harus lebih besar dari 0.';
    }
    final days = int.tryParse(rawEstimatedDays.trim());
    if (days == null || days <= 0) {
      return 'Estimasi hari pengerjaan harus lebih besar dari 0.';
    }
    return null;
  }

  Future<bool> addService({
    required String name,
    required String description,
    required int pricePerKg,
    required int estimatedDays,
  }) async {
    isSubmitting.value = true;
    try {
      await _serviceRepository.addService(
        name: name,
        description: description,
        pricePerKg: pricePerKg,
        estimatedDays: estimatedDays,
      );
      isSubmitting.value = false;
      _showFeedback(
        title: 'Berhasil',
        message: 'Layanan "${name.trim()}" berhasil ditambahkan.',
      );
      return true;
    } on ServiceFailure catch (e) {
      isSubmitting.value = false;
      _showFeedback(title: 'Gagal', message: e.message, isError: true);
      return false;
    }
  }

  Future<bool> updateService({
    required String id,
    required String name,
    required String description,
    required int pricePerKg,
    required int estimatedDays,
  }) async {
    isSubmitting.value = true;
    try {
      await _serviceRepository.updateService(
        id: id,
        name: name,
        description: description,
        pricePerKg: pricePerKg,
        estimatedDays: estimatedDays,
      );
      isSubmitting.value = false;
      _showFeedback(
        title: 'Berhasil',
        message: 'Layanan "${name.trim()}" berhasil diperbarui.',
      );
      return true;
    } on ServiceFailure catch (e) {
      isSubmitting.value = false;
      _showFeedback(title: 'Gagal', message: e.message, isError: true);
      return false;
    }
  }

  Future<void> deleteService(String id, {String? name}) async {
    isSubmitting.value = true;
    try {
      await _serviceRepository.deleteService(id);
      isSubmitting.value = false;
      _showFeedback(
        title: 'Berhasil',
        message: name != null
            ? 'Layanan "$name" berhasil dihapus.'
            : 'Layanan berhasil dihapus.',
      );
    } on ServiceFailure catch (e) {
      isSubmitting.value = false;
      _showFeedback(title: 'Gagal', message: e.message, isError: true);
    }
  }

  Future<void> toggleServiceActive(LaundryServiceModel service) async {
    final nextActive = !service.isActive;
    try {
      await _serviceRepository.toggleServiceActive(
        id: service.id,
        isActive: nextActive,
      );
      _showFeedback(
        title: 'Status Diperbarui',
        message:
            'Layanan "${service.name}" ${nextActive ? 'diaktifkan' : 'dinonaktifkan'}.',
      );
    } on ServiceFailure catch (e) {
      _showFeedback(title: 'Gagal', message: e.message, isError: true);
    }
  }

  void _showFeedback({
    required String title,
    required String message,
    bool isError = false,
  }) {
    if (Get.context == null) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? AppColors.surface : AppColors.primaryLight,
      colorText: isError ? AppColors.danger : AppColors.primaryDark,
      margin: const EdgeInsets.all(16),
    );
  }
}
