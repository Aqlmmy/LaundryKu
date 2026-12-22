import 'package:get/get.dart';

import '../../../data/models/order_model.dart';
import '../../../data/services/owner_demo_service.dart';

/// Controller Dashboard Owner berbasis data demo lokal (Milestone 06D).
class OwnerDashboardController extends GetxController {
  OwnerDashboardController({OwnerDemoService? demoService})
      : _demoService = demoService ?? const OwnerDemoService();

  final OwnerDemoService _demoService;

  final RxList<OrderModel> demoOrders = <OrderModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardDemo();
  }

  void loadDashboardDemo() {
    demoOrders.assignAll(_demoService.getDemoOrders());
  }

  int get totalOrdersCount => demoOrders.length;

  int get pendingCount => demoOrders
      .where((o) => o.orderStatus == OrderStatus.pendingConfirmation)
      .length;

  int get processingCount => demoOrders
      .where(
        (o) =>
            o.orderStatus == OrderStatus.accepted ||
            o.orderStatus == OrderStatus.washing ||
            o.orderStatus == OrderStatus.drying ||
            o.orderStatus == OrderStatus.ironing,
      )
      .length;

  int get completedCount => demoOrders
      .where(
        (o) =>
            o.orderStatus == OrderStatus.completed ||
            o.orderStatus == OrderStatus.pickedUp,
      )
      .length;

  /// Total pendapatan demo dihitung hanya dari pesanan berstatus lunas.
  int get paidRevenueTotal => demoOrders
      .where((o) => o.paymentStatus == PaymentStatus.paid)
      .fold(0, (sum, o) => sum + o.estimatedCost);

  List<OrderModel> get recentOrders => demoOrders.take(3).toList();
}
