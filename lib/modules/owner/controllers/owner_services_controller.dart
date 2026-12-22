import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/laundry_service_model.dart';
import '../../../data/services/owner_demo_service.dart';

/// Controller CRUD lokal sementara untuk manajemen layanan Owner (Milestone 05).
class OwnerServicesController extends GetxController {
  OwnerServicesController({OwnerDemoService? demoService})
      : _demoService = demoService ?? const OwnerDemoService();

  final OwnerDemoService _demoService;

  final RxList<LaundryServiceModel> services = <LaundryServiceModel>[].obs;
  final RxBool isDemoData = true.obs;

  @override
  void onInit() {
    super.onInit();
    services.assignAll(_demoService.getDemoServices());
  }

  String? validateServiceForm({
    required String name,
    required String rawPrice,
    required String duration,
  }) {
    if (name.trim().isEmpty) {
      return 'Nama layanan wajib diisi.';
    }
    final price = int.tryParse(rawPrice.trim());
    if (price == null || price <= 0) {
      return 'Harga per kg harus berupa angka lebih dari 0.';
    }
    if (duration.trim().isEmpty) {
      return 'Estimasi pengerjaan wajib diisi.';
    }
    return null;
  }

  void addService({
    required String name,
    required String description,
    required int pricePerKg,
    required String estimatedDuration,
  }) {
    final newService = LaundryServiceModel(
      id: 'demo_srv_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim().isEmpty
          ? 'Layanan laundry berkualitas.'
          : description.trim(),
      pricePerKg: pricePerKg,
      estimatedDuration: estimatedDuration.trim(),
      icon: Icons.local_laundry_service_rounded,
      isActive: true,
    );
    services.insert(0, newService);
    _showDemoFeedback(
      'Layanan "${newService.name}" ditambahkan (simulasi lokal).',
    );
  }

  void updateService({
    required String id,
    required String name,
    required String description,
    required int pricePerKg,
    required String estimatedDuration,
  }) {
    final index = services.indexWhere((s) => s.id == id);
    if (index == -1) return;

    final updated = services[index].copyWith(
      name: name.trim(),
      description: description.trim().isEmpty
          ? 'Layanan laundry berkualitas.'
          : description.trim(),
      pricePerKg: pricePerKg,
      estimatedDuration: estimatedDuration.trim(),
    );
    services[index] = updated;
    _showDemoFeedback(
      'Layanan "${updated.name}" diperbarui (simulasi lokal).',
    );
  }

  void deleteService(String id) {
    final index = services.indexWhere((s) => s.id == id);
    if (index == -1) return;
    final removed = services.removeAt(index);
    _showDemoFeedback(
      'Layanan "${removed.name}" dihapus (simulasi lokal).',
    );
  }

  void toggleServiceActive(String id) {
    final index = services.indexWhere((s) => s.id == id);
    if (index == -1) return;
    final current = services[index];
    final nextActive = !current.isActive;
    services[index] = current.copyWith(isActive: nextActive);
    _showDemoFeedback(
      'Layanan "${current.name}" ${nextActive ? 'diaktifkan' : 'dinonaktifkan'} (simulasi lokal).',
    );
  }

  void _showDemoFeedback(String message) {
    if (Get.context == null) return;
    Get.snackbar(
      'Perubahan Demo',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryLight,
      colorText: AppColors.primaryDark,
      margin: const EdgeInsets.all(16),
    );
  }
}
