import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/laundry_service_model.dart';
import '../../../data/repositories/service_repository.dart';

/// Controller utama untuk navigasi tab dan state Home Customer (Milestone 06B).
class CustomerMainController extends GetxController {
  CustomerMainController({required ServiceRepository serviceRepository})
      : _serviceRepository = serviceRepository;

  final ServiceRepository _serviceRepository;

  final RxInt currentIndex = 0.obs;
  final RxBool hasActiveOrder = false.obs;
  final RxList<LaundryServiceModel> activeServices =
      <LaundryServiceModel>[].obs;
  final RxBool isLoadingServices = true.obs;
  final RxString servicesError = ''.obs;

  StreamSubscription<List<LaundryServiceModel>>? _servicesSubscription;

  @override
  void onInit() {
    super.onInit();
    subscribeActiveServices();
  }

  @override
  void onClose() {
    _servicesSubscription?.cancel();
    _servicesSubscription = null;
    super.onClose();
  }

  /// Memulai stream layanan aktif dari Firestore dengan pencegahan listener ganda.
  void subscribeActiveServices() {
    _servicesSubscription?.cancel();
    isLoadingServices.value = true;
    servicesError.value = '';

    _servicesSubscription = _serviceRepository.watchActiveServices().listen(
      (items) {
        activeServices.assignAll(items);
        isLoadingServices.value = false;
        servicesError.value = '';
      },
      onError: (Object error) {
        isLoadingServices.value = false;
        servicesError.value = error is ServiceFailure
            ? error.message
            : 'Gagal memuat daftar layanan.';
      },
    );
  }

  /// Mengubah tab aktif pada bottom navigation Customer.
  void changeTab(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
  }

  /// Memformat nominal rupiah sederhana untuk estimasi harga layanan.
  String formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  /// Placeholder interaksi tombol notifikasi pada Customer Home.
  void onNotificationTap() {
    Get.snackbar(
      'Notifikasi',
      'Notifikasi pesanan akan tersedia pada tahap berikutnya.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryLight,
      colorText: AppColors.primaryDark,
      margin: const EdgeInsets.all(16),
    );
  }
}
