import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/laundry_service_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../../auth/controllers/auth_controller.dart';

/// Controller utama untuk navigasi tab dan state Home Customer (Milestone 06C).
class CustomerMainController extends GetxController {
  CustomerMainController({
    required ServiceRepository serviceRepository,
    required OrderRepository orderRepository,
    AuthController? authController,
  })  : _serviceRepository = serviceRepository,
        _orderRepository = orderRepository,
        _authController = authController;

  final ServiceRepository _serviceRepository;
  final OrderRepository _orderRepository;
  final AuthController? _authController;

  final RxInt currentIndex = 0.obs;
  final RxBool hasActiveOrder = false.obs;
  final RxList<OrderModel> activeOrders = <OrderModel>[].obs;
  final RxList<LaundryServiceModel> activeServices =
      <LaundryServiceModel>[].obs;
  final RxBool isLoadingServices = true.obs;
  final RxString servicesError = ''.obs;
  final RxBool isOfflineServices = false.obs;

  StreamSubscription<List<LaundryServiceModel>>? _servicesSubscription;
  StreamSubscription<List<OrderModel>>? _activeOrdersSubscription;

  @override
  void onInit() {
    super.onInit();
    subscribeActiveServices();
    subscribeActiveOrders();
  }

  @override
  void onClose() {
    _servicesSubscription?.cancel();
    _servicesSubscription = null;
    _activeOrdersSubscription?.cancel();
    _activeOrdersSubscription = null;
    super.onClose();
  }

  String get _customerId {
    final auth = _authController ??
        (Get.isRegistered<AuthController>()
            ? Get.find<AuthController>()
            : null);
    return auth?.currentUserProfile.value?.uid ?? '';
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
        isOfflineServices.value = false;
      },
      onError: (Object error) async {
        final cached =
            await _serviceRepository.getCachedServices(activeOnly: true);
        isLoadingServices.value = false;
        if (cached.isNotEmpty) {
          activeServices.assignAll(cached);
          isOfflineServices.value = true;
          servicesError.value = '';
        } else {
          isOfflineServices.value = false;
          servicesError.value = error is ServiceFailure
              ? error.message
              : 'Gagal memuat daftar layanan.';
        }
      },
    );
  }

  /// Memantau pesanan aktif pengguna untuk ringkasan pada tab Home.
  void subscribeActiveOrders() {
    _activeOrdersSubscription?.cancel();
    final uid = _customerId;
    if (uid.isEmpty) {
      activeOrders.clear();
      hasActiveOrder.value = false;
      return;
    }

    _activeOrdersSubscription =
        _orderRepository.watchCustomerActiveOrders(uid).listen(
      (items) {
        activeOrders.assignAll(items);
        hasActiveOrder.value = items.isNotEmpty;
      },
      onError: (_) async {
        final cached = await _orderRepository.getCachedCustomerOrders(
          uid,
          activeOnly: true,
        );
        if (cached.isNotEmpty) {
          activeOrders.assignAll(cached);
          hasActiveOrder.value = true;
        }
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
