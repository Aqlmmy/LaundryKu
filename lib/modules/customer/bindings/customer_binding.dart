import 'package:get/get.dart';

import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/service_repository.dart';
import '../controllers/customer_booking_controller.dart';
import '../controllers/customer_history_controller.dart';
import '../controllers/customer_main_controller.dart';
import '../controllers/customer_tracking_controller.dart';

/// Binding untuk modul Customer.
class CustomerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerMainController>(
      () => CustomerMainController(
        serviceRepository: Get.find<ServiceRepository>(),
        orderRepository: Get.find<OrderRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<CustomerBookingController>(
      () => CustomerBookingController(
        serviceRepository: Get.find<ServiceRepository>(),
        orderRepository: Get.find<OrderRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<CustomerTrackingController>(
      () => CustomerTrackingController(
        orderRepository: Get.find<OrderRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<CustomerHistoryController>(
      () => CustomerHistoryController(
        orderRepository: Get.find<OrderRepository>(),
      ),
      fenix: true,
    );
  }
}
