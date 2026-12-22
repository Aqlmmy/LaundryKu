import 'package:get/get.dart';

import '../../../data/services/auth_service.dart';
import '../../../data/services/user_profile_service.dart';
import '../controllers/auth_controller.dart';

/// Binding untuk modul autentikasi.
///
/// Menggunakan [permanent: true] karena [AuthController] dipakai lintas rute
/// (Splash -> Login -> OTP -> Customer/Owner -> Logout) sehingga tidak
/// ter-dispose di tengah transisi `Get.offAllNamed`.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthController>()) {
      Get.put<AuthController>(
        AuthController(
          authService: Get.find<AuthService>(),
          userProfileService: Get.find<UserProfileService>(),
        ),
        permanent: true,
      );
    }
  }
}
