import 'package:get/get.dart';

import '../../data/models/user_model.dart';
import '../../modules/auth/bindings/auth_binding.dart';
import '../../modules/auth/views/auth_home_view.dart';
import '../../modules/auth/views/login_view.dart';
import '../../modules/auth/views/otp_view.dart';
import '../../modules/auth/views/splash_view.dart';
import '../../modules/customer/bindings/customer_binding.dart';
import '../../modules/customer/views/customer_main_view.dart';
import '../../modules/owner/bindings/owner_binding.dart';
import '../../modules/owner/views/owner_main_view.dart';
import 'app_routes.dart';
import 'auth_middleware.dart';

class AppPages {
  AppPages._();

  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.otp,
      page: () => const OtpView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.authHome,
      page: () => const AuthHomeView(),
      binding: AuthBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.customerHome,
      page: () => const CustomerMainView(),
      bindings: [AuthBinding(), CustomerBinding()],
      middlewares: [AuthMiddleware(requiredRole: UserRole.customer)],
    ),
    GetPage(
      name: AppRoutes.ownerDashboard,
      page: () => const OwnerMainView(),
      bindings: [AuthBinding(), OwnerBinding()],
      middlewares: [AuthMiddleware(requiredRole: UserRole.owner)],
    ),
  ];
}
