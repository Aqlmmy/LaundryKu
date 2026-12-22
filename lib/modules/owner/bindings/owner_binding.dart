import 'package:get/get.dart';

import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../data/services/owner_demo_service.dart';
import '../controllers/owner_dashboard_controller.dart';
import '../controllers/owner_main_controller.dart';
import '../controllers/owner_orders_controller.dart';
import '../controllers/owner_services_controller.dart';
import '../controllers/owner_transactions_controller.dart';

/// Binding untuk seluruh modul Owner LaundryKu.
class OwnerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OwnerDemoService>(
      OwnerDemoService.new,
      fenix: true,
    );
    Get.lazyPut<OwnerMainController>(
      OwnerMainController.new,
      fenix: true,
    );
    Get.lazyPut<OwnerDashboardController>(
      () => OwnerDashboardController(
        demoService: Get.find<OwnerDemoService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<OwnerOrdersController>(
      () => OwnerOrdersController(
        orderRepository: Get.find<OrderRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<OwnerServicesController>(
      () => OwnerServicesController(
        serviceRepository: Get.find<ServiceRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<OwnerTransactionsController>(
      () => OwnerTransactionsController(
        demoService: Get.find<OwnerDemoService>(),
      ),
      fenix: true,
    );
  }
}
