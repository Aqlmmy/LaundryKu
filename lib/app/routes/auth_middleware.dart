import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/user_model.dart';
import '../../data/services/auth_service.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import 'app_routes.dart';

/// Middleware GetX untuk memproteksi rute berdasarkan status login dan role.
class AuthMiddleware extends GetMiddleware {
  AuthMiddleware({this.requiredRole});

  final UserRole? requiredRole;

  @override
  RouteSettings? redirect(String? route) {
    final isLoggedIn =
        Get.isRegistered<AuthService>() && Get.find<AuthService>().isLoggedIn;

    if (!isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }

    if (!Get.isRegistered<AuthController>()) {
      return const RouteSettings(name: AppRoutes.splash);
    }

    final profile = Get.find<AuthController>().currentUserProfile.value;
    if (profile == null) {
      return const RouteSettings(name: AppRoutes.splash);
    }

    if (requiredRole != null && profile.role != requiredRole) {
      return RouteSettings(
        name: profile.role == UserRole.owner
            ? AppRoutes.ownerDashboard
            : AppRoutes.customerHome,
      );
    }

    return null;
  }
}
