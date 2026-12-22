import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/laundry_service_model.dart';
import '../../../data/services/customer_demo_service.dart';

/// Controller utama untuk navigasi tab dan state Customer UI Foundation.
class CustomerMainController extends GetxController {
  CustomerMainController({CustomerDemoService? demoService})
      : _demoService = demoService ?? const CustomerDemoService();

  final CustomerDemoService _demoService;

  final RxInt currentIndex = 0.obs;
  final RxBool hasActiveOrder = false.obs;
  final RxList<LaundryServiceModel> demoServices = <LaundryServiceModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    demoServices.assignAll(_demoService.getDemoServices());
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
