import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:laundryku/app/bindings/initial_binding.dart';
import 'package:laundryku/app/constants/app_constants.dart';
import 'package:laundryku/app/routes/app_pages.dart';
import 'package:laundryku/app/routes/app_routes.dart';
import 'package:laundryku/app/theme/app_theme.dart';
import 'package:laundryku/data/models/user_model.dart';
import 'package:laundryku/data/services/auth_service.dart';
import 'package:laundryku/data/services/user_profile_service.dart';
import 'package:laundryku/modules/auth/controllers/auth_controller.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService({required this.loggedIn});

  bool loggedIn;

  @override
  bool get isLoggedIn => loggedIn;

  @override
  Future<void> signOut() async {
    loggedIn = false;
  }
}

void main() {
  tearDown(Get.reset);

  testWidgets('Splash screen renders and navigates to Login screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
      ),
    );

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appDescription), findsOneWidget);
    expect(find.text('Mulai Sekarang'), findsOneWidget);

    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Kirim OTP'), findsOneWidget);
  });

  testWidgets('Login screen validates empty phone and unconfigured Firebase', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.login,
        getPages: AppPages.pages,
      ),
    );

    await tester.tap(find.text('Kirim OTP'));
    await tester.pump();

    expect(find.text('Nomor HP belum valid'), findsOneWidget);

    Get.closeAllSnackbars();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '081234567890');
    await tester.tap(find.text('Kirim OTP'));
    await tester.pump();

    expect(find.text('Gagal mengirim OTP'), findsOneWidget);

    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
  });

  testWidgets('OTP screen renders and validates OTP length', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.otp,
        getPages: AppPages.pages,
      ),
    );

    Get.find<AuthController>().formattedPhone.value = '+6281234567890';
    await tester.pump();

    expect(find.text('Verifikasi OTP'), findsOneWidget);
    expect(find.text('Masukkan Kode OTP'), findsOneWidget);
    expect(find.textContaining('+6281234567890'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123');
    await tester.tap(find.text('Verifikasi'));
    await tester.pump();

    expect(find.text('Kode OTP belum valid'), findsOneWidget);

    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
  });

  testWidgets('Unauthenticated user is redirected to Login from protected route',
      (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialBinding: InitialBinding(),
        initialRoute: AppRoutes.ownerDashboard,
        getPages: AppPages.pages,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Owner Dashboard'), findsNothing);
  });

  testWidgets('Customer role cannot access Owner Dashboard and sees Customer Home',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    final controller = Get.put<AuthController>(
      AuthController(
        authService: fakeAuth,
        userProfileService: profileService,
      ),
    );
    controller.currentUserProfile.value = UserModel(
      uid: 'cust_1',
      name: 'Siti',
      phoneNumber: '+6281234567890',
      role: UserRole.customer,
      createdAt: DateTime(2026, 12, 23),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.ownerDashboard,
        getPages: AppPages.pages,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Customer Home'), findsOneWidget);
    expect(find.text('Role: Customer'), findsOneWidget);
    expect(find.text('Owner Dashboard'), findsNothing);
  });

  testWidgets('Owner role can access Owner Dashboard', (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    final controller = Get.put<AuthController>(
      AuthController(
        authService: fakeAuth,
        userProfileService: profileService,
      ),
    );
    controller.currentUserProfile.value = UserModel(
      uid: 'owner_1',
      name: 'Pak Budi',
      phoneNumber: '+6281111111111',
      role: UserRole.owner,
      createdAt: DateTime(2026, 12, 23),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.ownerDashboard,
        getPages: AppPages.pages,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Owner Dashboard'), findsOneWidget);
    expect(find.text('Role: Owner'), findsOneWidget);
    expect(find.text('Pak Budi'), findsOneWidget);
  });

  testWidgets(
      'Customer logout returns to Login and phone TextField remains usable across cycles',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    final controller = Get.put<AuthController>(
      AuthController(
        authService: fakeAuth,
        userProfileService: profileService,
      ),
      permanent: true,
    );
    controller.currentUserProfile.value = UserModel(
      uid: 'cust_1',
      name: 'Siti',
      phoneNumber: '+6281234567890',
      role: UserRole.customer,
      createdAt: DateTime(2026, 12, 23),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.customerHome,
        getPages: AppPages.pages,
      ),
    );
    await tester.pumpAndSettle();

    // Siklus 1: Logout dari Customer Home lalu isi nomor HP di LoginView
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '081234567890');
    await tester.pump();
    expect(controller.phoneController.text, '081234567890');

    // Siklus 2: Login lagi sebagai Owner -> Logout -> isi nomor HP lagi
    fakeAuth.loggedIn = true;
    controller.currentUserProfile.value = UserModel(
      uid: 'owner_1',
      name: 'Pak Budi',
      phoneNumber: '+6281111111111',
      role: UserRole.owner,
      createdAt: DateTime(2026, 12, 23),
    );
    Get.offAllNamed(AppRoutes.ownerDashboard);
    await tester.pumpAndSettle();

    expect(find.text('Owner Dashboard'), findsOneWidget);
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '089876543210');
    await tester.pump();
    expect(controller.phoneController.text, '089876543210');
  });
}
