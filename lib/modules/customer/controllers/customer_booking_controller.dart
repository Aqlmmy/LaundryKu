import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/laundry_service_model.dart';
import '../../../data/repositories/service_repository.dart';

/// Controller untuk form dan kalkulasi estimasi pemesanan laundry (Milestone 06B).
class CustomerBookingController extends GetxController {
  CustomerBookingController({required ServiceRepository serviceRepository})
      : _serviceRepository = serviceRepository;

  final ServiceRepository _serviceRepository;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final RxList<LaundryServiceModel> services = <LaundryServiceModel>[].obs;
  final RxBool isLoadingServices = true.obs;
  final RxString servicesError = ''.obs;
  final Rxn<LaundryServiceModel> selectedService = Rxn<LaundryServiceModel>();
  final RxDouble parsedWeight = 0.0.obs;
  final RxString formError = ''.obs;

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
    weightController.dispose();
    notesController.dispose();
    super.onClose();
  }

  /// Memulai stream layanan aktif dari Firestore dengan pencegahan listener ganda.
  void subscribeActiveServices() {
    _servicesSubscription?.cancel();
    isLoadingServices.value = true;
    servicesError.value = '';

    _servicesSubscription = _serviceRepository.watchActiveServices().listen(
      (items) {
        services.assignAll(items);
        if (selectedService.value != null &&
            !items.any((s) => s.id == selectedService.value!.id)) {
          selectedService.value = null;
        }
        isLoadingServices.value = false;
        servicesError.value = '';
      },
      onError: (Object error) {
        isLoadingServices.value = false;
        servicesError.value = error is ServiceFailure
            ? error.message
            : 'Gagal memuat layanan laundry.';
      },
    );
  }

  /// Menghitung estimasi biaya (harga per kg × berat) secara terpusat.
  static int calculateEstimatedCost({
    required LaundryServiceModel? service,
    required double weightKg,
  }) {
    if (service == null || weightKg <= 0) {
      return 0;
    }
    return (service.pricePerKg * weightKg).round();
  }

  int get estimatedCost => calculateEstimatedCost(
        service: selectedService.value,
        weightKg: parsedWeight.value,
      );

  void selectService(LaundryServiceModel service) {
    selectedService.value = service;
    formError.value = '';
  }

  void onWeightChanged(String rawValue) {
    formError.value = '';
    final normalized = rawValue.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    parsedWeight.value = (parsed != null && parsed > 0) ? parsed : 0.0;
  }

  /// Memvalidasi input Booking dan mengembalikan pesan error jika tidak valid.
  String? validateBooking() {
    if (selectedService.value == null) {
      return 'Pilih layanan laundry terlebih dahulu.';
    }

    final rawWeight = weightController.text.trim().replaceAll(',', '.');
    if (rawWeight.isEmpty) {
      return 'Masukkan estimasi berat pakaian terlebih dahulu.';
    }

    final weight = double.tryParse(rawWeight);
    if (weight == null || weight <= 0) {
      return 'Estimasi berat harus lebih besar dari 0 kg.';
    }

    return null;
  }

  /// Memvalidasi form; mengembalikan true jika siap menampilkan dialog simulasi.
  bool confirmBooking() {
    final error = validateBooking();
    if (error != null) {
      formError.value = error;
      return false;
    }
    formError.value = '';
    return true;
  }

  /// Mereset input form setelah simulasi konfirmasi ditutup.
  void resetForm() {
    selectedService.value = null;
    weightController.clear();
    notesController.clear();
    parsedWeight.value = 0.0;
    formError.value = '';
  }
}
