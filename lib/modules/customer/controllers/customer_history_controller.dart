import 'package:get/get.dart';

import '../../../data/models/order_model.dart';
import '../../../data/services/customer_demo_service.dart';

/// Controller untuk daftar riwayat pesanan Customer (Milestone 04B).
class CustomerHistoryController extends GetxController {
  CustomerHistoryController({CustomerDemoService? demoService})
      : _demoService = demoService ?? const CustomerDemoService();

  final CustomerDemoService _demoService;

  final RxList<OrderModel> historyOrders = <OrderModel>[].obs;
  final RxBool isDemoData = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadDemoHistory();
  }

  void loadDemoHistory() {
    historyOrders.assignAll(_demoService.getDemoHistoryOrders());
    isDemoData.value = true;
  }

  void clearHistory() {
    historyOrders.clear();
  }
}
