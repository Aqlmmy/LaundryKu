import 'package:get/get.dart';

import '../../../data/models/order_model.dart';
import '../../../data/services/customer_demo_service.dart';

/// Controller untuk pemantauan pesanan aktif Customer (Milestone 04B).
class CustomerTrackingController extends GetxController {
  CustomerTrackingController({CustomerDemoService? demoService})
      : _demoService = demoService ?? const CustomerDemoService();

  final CustomerDemoService _demoService;

  final RxList<OrderModel> activeOrders = <OrderModel>[].obs;
  final RxBool isDemoData = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadDemoOrders();
  }

  void loadDemoOrders() {
    activeOrders.assignAll(_demoService.getDemoActiveOrders());
    isDemoData.value = true;
  }

  void clearOrders() {
    activeOrders.clear();
  }

  int stepIndexForStatus(OrderStatus status) {
    return OrderStatus.values.indexOf(status);
  }
}
