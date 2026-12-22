import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/laundry_service_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../../auth/controllers/auth_controller.dart';

/// Controller untuk form pemesanan laundry dan pembuatan order ke Firestore (Milestone 06C).
class CustomerBookingController extends GetxController {
  CustomerBookingController({
    required ServiceRepository serviceRepository,
    required OrderRepository orderRepository,
    AuthController? authController,
  })  : _serviceRepository = serviceRepository,
        _orderRepository = orderRepository,
        _authController = authController;

  final ServiceRepository _serviceRepository;
  final OrderRepository _orderRepository;
  final AuthController? _authController;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final RxList<LaundryServiceModel> services = <LaundryServiceModel>[].obs;
  final RxBool isLoadingServices = true.obs;
  final RxString servicesError = ''.obs;
  final RxBool isOfflineServices = false.obs;
  final Rxn<LaundryServiceModel> selectedService = Rxn<LaundryServiceModel>();
  final RxDouble parsedWeight = 0.0.obs;
  final RxString formError = ''.obs;
  final RxBool isSubmitting = false.obs;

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

  AuthController? get _resolvedAuth =>
      _authController ??
      (Get.isRegistered<AuthController>() ? Get.find<AuthController>() : null);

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
        isOfflineServices.value = false;
      },
      onError: (Object error) async {
        final cached =
            await _serviceRepository.getCachedServices(activeOnly: true);
        isLoadingServices.value = false;
        if (cached.isNotEmpty) {
          services.assignAll(cached);
          isOfflineServices.value = true;
          servicesError.value = '';
        } else {
          isOfflineServices.value = false;
          servicesError.value = error is ServiceFailure
              ? error.message
              : 'Gagal memuat layanan laundry.';
        }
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
    final service = selectedService.value;
    if (service == null) {
      return 'Pilih layanan laundry terlebih dahulu.';
    }
    if (!service.isActive) {
      return 'Layanan yang dipilih sudah tidak aktif.';
    }

    final rawWeight = weightController.text.trim().replaceAll(',', '.');
    if (rawWeight.isEmpty) {
      return 'Masukkan estimasi berat pakaian terlebih dahulu.';
    }

    final weight = double.tryParse(rawWeight);
    if (weight == null || weight <= 0) {
      return 'Estimasi berat harus lebih besar dari 0 kg.';
    }

    final auth = _resolvedAuth;
    final profile = auth?.currentUserProfile.value;
    if (profile == null || profile.uid.trim().isEmpty) {
      return 'Sesi pengguna tidak ditemukan. Silakan login ulang.';
    }

    return null;
  }

  /// Mengirim pesanan ke Firestore dan mengembalikan ID dokumen pesanan jika berhasil.
  Future<String?> submitOrder() async {
    if (isSubmitting.value) return null;

    final error = validateBooking();
    if (error != null) {
      formError.value = error;
      return null;
    }

    final profile = _resolvedAuth!.currentUserProfile.value!;
    final service = selectedService.value!;
    final weight = parsedWeight.value;
    final notes = notesController.text.trim();

    formError.value = '';
    isSubmitting.value = true;

    try {
      final orderId = await _orderRepository.createOrder(
        customerId: profile.uid,
        customerName: profile.name,
        customerPhone: profile.phoneNumber,
        serviceId: service.id,
        estimatedWeight: weight,
        notes: notes,
      );
      isSubmitting.value = false;
      return orderId;
    } on OrderFailure catch (e) {
      isSubmitting.value = false;
      formError.value = e.message;
      return null;
    }
  }

  /// Mereset input form setelah pesanan berhasil dibuat.
  void resetForm() {
    selectedService.value = null;
    weightController.clear();
    notesController.clear();
    parsedWeight.value = 0.0;
    formError.value = '';
  }
}
