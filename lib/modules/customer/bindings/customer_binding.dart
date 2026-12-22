import 'package:get/get.dart';

import '../../../data/repositories/service_repository.dart';
import '../../../data/services/customer_demo_service.dart';
import '../controllers/customer_booking_controller.dart';
import '../controllers/customer_history_controller.dart';
import '../controllers/customer_main_controller.dart';
import '../controllers/customer_tracking_controller.dart';

/// Binding untuk modul Customer.
class CustomerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerDemoService>(
      CustomerDemoService.new,
      fenix: true,
    );
    Get.lazyPut<CustomerMainController>(
      () => CustomerMainController(
        serviceRepository: Get.find<ServiceRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<CustomerBookingController>(
      () => CustomerBookingController(
        serviceRepository: Get.find<ServiceRepository>(),
      ),
      fenix: true,
    );
    Get.lazyPut<CustomerTrackingController>(
      () => CustomerTrackingController(
        demoService: Get.find<CustomerDemoService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<CustomerHistoryController>(
      () => CustomerHistoryController(
        demoService: Get.find<CustomerDemoService>(),
      ),
      fenix: true,
    );
  }
}
