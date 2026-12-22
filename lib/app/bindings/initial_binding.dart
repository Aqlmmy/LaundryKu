import 'package:get/get.dart';

import '../../data/repositories/order_repository.dart';
import '../../data/repositories/service_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/firebase_service.dart';
import '../../data/services/local_database_service.dart';
import '../../data/services/user_profile_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FirebaseService>(FirebaseService.new, fenix: true);
    Get.lazyPut<LocalDatabaseService>(LocalDatabaseService.new, fenix: true);
    Get.lazyPut<AuthService>(
      () => AuthService(firebaseService: Get.find<FirebaseService>()),
      fenix: true,
    );
    Get.lazyPut<UserProfileService>(
      () => UserProfileService(firebaseService: Get.find<FirebaseService>()),
      fenix: true,
    );
    Get.lazyPut<ServiceRepository>(
      () => ServiceRepository(
        firebaseService: Get.find<FirebaseService>(),
        localDatabaseService: Get.find<LocalDatabaseService>(),
      ),
      fenix: true,
    );
    Get.lazyPut<OrderRepository>(
      () => OrderRepository(
        firebaseService: Get.find<FirebaseService>(),
        localDatabaseService: Get.find<LocalDatabaseService>(),
      ),
      fenix: true,
    );
  }
}
