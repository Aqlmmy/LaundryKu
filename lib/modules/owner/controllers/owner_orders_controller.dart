import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/order_model.dart';
import '../../../data/services/owner_demo_service.dart';

/// Controller untuk manajemen pesanan dan ringkasan dashboard Owner (Milestone 05).
class OwnerOrdersController extends GetxController {
  OwnerOrdersController({OwnerDemoService? demoService})
      : _demoService = demoService ?? const OwnerDemoService();

  final OwnerDemoService _demoService;

  final TextEditingController searchController = TextEditingController();

  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxString searchQuery = ''.obs;
  final Rxn<OrderStatus> selectedStatusFilter = Rxn<OrderStatus>();
  final RxBool isDemoData = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadDemoOrders();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void loadDemoOrders() {
    orders.assignAll(_demoService.getDemoOrders());
    isDemoData.value = true;
  }

  int get totalOrdersCount => orders.length;

  int get pendingCount => orders
      .where((o) => o.orderStatus == OrderStatus.pendingConfirmation)
      .length;

  int get processingCount => orders
      .where(
        (o) =>
            o.orderStatus == OrderStatus.accepted ||
            o.orderStatus == OrderStatus.washing ||
            o.orderStatus == OrderStatus.drying ||
            o.orderStatus == OrderStatus.ironing,
      )
      .length;

  int get completedCount => orders
      .where(
        (o) =>
            o.orderStatus == OrderStatus.completed ||
            o.orderStatus == OrderStatus.pickedUp,
      )
      .length;

  /// Pendapatan demo dihitung hanya dari pesanan berstatus pembayaran lunas.
  int get paidRevenueTotal => orders
      .where((o) => o.paymentStatus == PaymentStatus.paid)
      .fold(0, (sum, o) => sum + o.estimatedCost);

  List<OrderModel> get recentOrders => orders.take(3).toList();

  List<OrderModel> get filteredOrders {
    final query = searchQuery.value.trim().toLowerCase();
    final statusFilter = selectedStatusFilter.value;

    return orders.where((order) {
      final matchesStatus =
          statusFilter == null || order.orderStatus == statusFilter;
      if (!matchesStatus) return false;
      if (query.isEmpty) return true;

      return order.orderNumber.toLowerCase().contains(query) ||
          order.customerName.toLowerCase().contains(query) ||
          order.serviceName.toLowerCase().contains(query);
    }).toList();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void setStatusFilter(OrderStatus? status) {
    selectedStatusFilter.value = status;
  }

  /// Simulasi menerima pesanan yang menunggu konfirmasi.
  void acceptOrder(String orderId) {
    updateOrderStatus(orderId, OrderStatus.accepted);
  }

  /// Simulasi menolak pesanan yang menunggu konfirmasi.
  void rejectOrder(String orderId) {
    final index = orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;
    final removed = orders.removeAt(index);
    _showDemoFeedback(
      'Simulasi: Pesanan ${removed.orderNumber} ditolak (data demo lokal).',
    );
  }

  /// Simulasi memperbarui status proses laundry tanpa mengubah status pembayaran.
  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    final index = orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;

    final current = orders[index];
    orders[index] = current.copyWith(orderStatus: newStatus);
    _showDemoFeedback(
      'Simulasi: Status ${current.orderNumber} diubah ke "${newStatus.label}".',
    );
  }

  /// Mengembalikan status berikutnya secara berurutan, atau null jika sudah pickedUp.
  OrderStatus? nextStatusFor(OrderStatus current) {
    final index = OrderStatus.values.indexOf(current);
    if (index < 0 || index >= OrderStatus.values.length - 1) {
      return null;
    }
    return OrderStatus.values[index + 1];
  }

  void _showDemoFeedback(String message) {
    if (Get.context == null) return;
    Get.snackbar(
      'Simulasi Lokal',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryLight,
      colorText: AppColors.primaryDark,
      margin: const EdgeInsets.all(16),
    );
  }
}
