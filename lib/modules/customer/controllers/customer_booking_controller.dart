import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/laundry_service_model.dart';
import '../../../data/services/customer_demo_service.dart';

/// Controller untuk form dan kalkulasi estimasi pemesanan laundry (Milestone 04B).
class CustomerBookingController extends GetxController {
  CustomerBookingController({CustomerDemoService? demoService})
      : _demoService = demoService ?? const CustomerDemoService();

  final CustomerDemoService _demoService;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final RxList<LaundryServiceModel> services = <LaundryServiceModel>[].obs;
  final Rxn<LaundryServiceModel> selectedService = Rxn<LaundryServiceModel>();
  final RxDouble parsedWeight = 0.0.obs;
  final RxString formError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    services.assignAll(_demoService.getDemoServices());
  }

  @override
  void onClose() {
    weightController.dispose();
    notesController.dispose();
    super.onClose();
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
