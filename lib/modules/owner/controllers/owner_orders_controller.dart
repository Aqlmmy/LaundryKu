import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/order_status_log_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../auth/controllers/auth_controller.dart';

/// Controller untuk manajemen pesanan Owner terhubung ke Firestore (Milestone 06C).
class OwnerOrdersController extends GetxController {
  OwnerOrdersController({
    required OrderRepository orderRepository,
    AuthController? authController,
  })  : _orderRepository = orderRepository,
        _authController = authController;

  final OrderRepository _orderRepository;
  final AuthController? _authController;

  final TextEditingController searchController = TextEditingController();

  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOfflineCache = false.obs;
  final RxString searchQuery = ''.obs;
  final Rxn<OrderStatus> selectedStatusFilter = Rxn<OrderStatus>();

  StreamSubscription<List<OrderModel>>? _ordersSubscription;

  @override
  void onInit() {
    super.onInit();
    subscribeOrders();
  }

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    _ordersSubscription = null;
    searchController.dispose();
    super.onClose();
  }

  String get _actorUid {
    final auth = _authController ??
        (Get.isRegistered<AuthController>()
            ? Get.find<AuthController>()
            : null);
    return auth?.currentUserProfile.value?.uid ?? '';
  }

  /// Memulai stream seluruh pesanan dari Firestore dengan pencegahan listener ganda.
  void subscribeOrders() {
    _ordersSubscription?.cancel();
    isLoading.value = true;
    errorMessage.value = '';

    _ordersSubscription = _orderRepository.watchAllOrders().listen(
      (items) {
        orders.assignAll(items);
        isLoading.value = false;
        errorMessage.value = '';
        isOfflineCache.value = false;
      },
      onError: (Object error) async {
        final cached = await _orderRepository.getCachedOwnerOrders();
        isLoading.value = false;
        if (cached.isNotEmpty) {
          orders.assignAll(cached);
          isOfflineCache.value = true;
          errorMessage.value = '';
        } else {
          isOfflineCache.value = false;
          errorMessage.value = error is OrderFailure
              ? error.message
              : 'Gagal memuat daftar pesanan.';
        }
      },
    );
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

  /// Pendapatan dihitung hanya dari pesanan berstatus pembayaran lunas.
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

  /// Menerima pesanan (`pending_confirmation` -> `accepted`).
  Future<void> acceptOrder(String orderId) {
    return updateOrderStatus(orderId, OrderStatus.accepted);
  }

  /// Menolak pesanan (`pending_confirmation` -> `rejected`, dokumen tetap disimpan).
  Future<void> rejectOrder(String orderId) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      await _orderRepository.rejectOrder(
        orderId: orderId,
        actorUid: _actorUid,
      );
      isSubmitting.value = false;
      _showFeedback(
        title: 'Pesanan Ditolak',
        message: 'Status pesanan berhasil diubah menjadi Ditolak.',
      );
    } on OrderFailure catch (e) {
      isSubmitting.value = false;
      _showFeedback(title: 'Gagal', message: e.message, isError: true);
    }
  }

  /// Memperbarui status proses laundry tanpa mengubah status pembayaran.
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      await _orderRepository.updateOrderStatus(
        orderId: orderId,
        newStatus: newStatus,
        actorUid: _actorUid,
      );
      isSubmitting.value = false;
      _showFeedback(
        title: 'Status Diperbarui',
        message: 'Status pesanan diubah ke "${newStatus.label}".',
      );
    } on OrderFailure catch (e) {
      isSubmitting.value = false;
      _showFeedback(title: 'Gagal', message: e.message, isError: true);
    }
  }

  /// Memperbarui berat aktual dan menghitung `finalPrice`.
  Future<bool> updateActualWeight({
    required String orderId,
    required double actualWeight,
  }) async {
    if (isSubmitting.value) return false;
    if (actualWeight <= 0) {
      _showFeedback(
        title: 'Input Tidak Valid',
        message: 'Berat aktual harus lebih besar dari 0 kg.',
        isError: true,
      );
      return false;
    }

    isSubmitting.value = true;
    try {
      await _orderRepository.updateActualWeight(
        orderId: orderId,
        actualWeight: actualWeight,
        actorUid: _actorUid,
      );
      isSubmitting.value = false;
      _showFeedback(
        title: 'Berat Aktual Disimpan',
        message: 'Berat aktual dan biaya final berhasil diperbarui.',
      );
      return true;
    } on OrderFailure catch (e) {
      isSubmitting.value = false;
      _showFeedback(title: 'Gagal', message: e.message, isError: true);
      return false;
    }
  }

  /// Memperbarui status pembayaran secara manual (misal menjadi Lunas).
  Future<void> updatePaymentStatus({
    required String orderId,
    required PaymentStatus paymentStatus,
  }) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      await _orderRepository.updatePaymentStatus(
        orderId: orderId,
        paymentStatus: paymentStatus,
        actorUid: _actorUid,
      );
      isSubmitting.value = false;
      _showFeedback(
        title: 'Pembayaran Diperbarui',
        message: 'Status pembayaran diubah menjadi ${paymentStatus.label}.',
      );
    } on OrderFailure catch (e) {
      isSubmitting.value = false;
      _showFeedback(title: 'Gagal', message: e.message, isError: true);
    }
  }

  /// Stream riwayat log status untuk detail pesanan.
  Stream<List<OrderStatusLogModel>> watchOrderLogs(String orderId) {
    return _orderRepository.watchOrderStatusLogs(orderId);
  }

  OrderStatus? nextStatusFor(OrderStatus current) => current.nextProgressStatus;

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
