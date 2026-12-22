import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:laundryku/app/bindings/initial_binding.dart';
import 'package:laundryku/app/constants/app_constants.dart';
import 'package:laundryku/app/routes/app_pages.dart';
import 'package:laundryku/app/routes/app_routes.dart';
import 'package:laundryku/app/theme/app_theme.dart';
import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/data/models/user_model.dart';
import 'package:laundryku/data/repositories/order_repository.dart';
import 'package:laundryku/data/repositories/service_repository.dart';
import 'package:laundryku/data/services/auth_service.dart';
import 'package:laundryku/data/services/user_profile_service.dart';
import 'package:laundryku/modules/auth/controllers/auth_controller.dart';

import 'helpers/fake_order_repository.dart';
import 'helpers/fake_service_repository.dart';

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

  testWidgets(
      'Unauthenticated user is redirected to Login from protected route',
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

  testWidgets(
      'Customer role cannot access Owner Dashboard and sees Customer Home',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(FakeServiceRepository());
    Get.put<OrderRepository>(FakeOrderRepository(initialOrders: const []));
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

    expect(find.text('Siti'), findsOneWidget);
    expect(find.text('Belum ada pesanan aktif'), findsOneWidget);
    expect(find.text('Layanan Laundry'), findsOneWidget);
    expect(find.text('Cuci Kering Lipat'), findsWidgets);
    expect(find.text('Cuci Bed Cover'), findsNothing);
    expect(find.text('Owner Dashboard'), findsNothing);
  });

  testWidgets(
      'Customer Main Layout switches 5 tabs and displays Home & Profile',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(FakeServiceRepository());
    Get.put<OrderRepository>(FakeOrderRepository(initialOrders: const []));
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

    expect(find.text('Siti'), findsOneWidget);
    expect(find.text('Belum ada pesanan aktif'), findsOneWidget);
    expect(find.text('Cuci Kering Lipat'), findsWidgets);
    expect(find.text('Cuci Bed Cover'), findsNothing);
    expect(find.text('Alur Layanan Self-Service'), findsOneWidget);

    await tester.tap(find.text('Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Booking Laundry'), findsOneWidget);
    expect(find.text('Konfirmasi Booking'), findsOneWidget);

    await tester.tap(find.text('Tracking'));
    await tester.pumpAndSettle();
    expect(find.text('Tracking Pesanan'), findsOneWidget);
    expect(find.text('Belum ada pesanan aktif'), findsWidgets);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Pesanan'), findsOneWidget);
    expect(find.text('Belum ada riwayat pesanan'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('Role: Customer'), findsOneWidget);
    expect(find.text('+6281234567890'), findsNWidgets(2));
  });

  testWidgets('Booking calculates cost, validates, and creates Firestore order',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(FakeServiceRepository());
    Get.put<OrderRepository>(FakeOrderRepository(initialOrders: const []));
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

    await tester.tap(find.text('Booking'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Konfirmasi Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konfirmasi Booking'));
    await tester.pump();
    expect(find.text('Pilih layanan laundry terlebih dahulu.'), findsOneWidget);

    await tester.ensureVisible(find.text('Cuci Kering Lipat').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cuci Kering Lipat').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(TextField).first);
    await tester.enterText(find.byType(TextField).first, '3');
    await tester.pumpAndSettle();

    expect(find.text('Rp 18.000'), findsOneWidget);

    await tester.ensureVisible(find.text('Konfirmasi Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konfirmasi Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Berhasil Dibuat'), findsOneWidget);
    await tester.tap(find.text('Lihat Tracking'));
    await tester.pumpAndSettle();
    expect(find.text('Tracking Pesanan'), findsOneWidget);
  });

  testWidgets('Tracking & History show customer orders and open detail sheet',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(FakeServiceRepository());
    Get.put<OrderRepository>(FakeOrderRepository());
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

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.textContaining('LK-ORD101'), findsOneWidget);
    expect(find.textContaining('LK-ORD201'), findsNothing);

    await tester.tap(find.textContaining('LK-ORD101'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Pesanan'), findsOneWidget);
    expect(find.text('Status Pesanan'), findsOneWidget);
    expect(find.text('Status Pembayaran'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
  });

  testWidgets('Owner role can access Owner Dashboard', (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(FakeServiceRepository());
    Get.put<OrderRepository>(FakeOrderRepository());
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

    expect(find.text('Pak Budi'), findsOneWidget);
    expect(find.text('Ringkasan Pendapatan (Demo)'), findsOneWidget);
    expect(find.text('Pesanan Terbaru'), findsOneWidget);
  });

  testWidgets(
      'Owner Main Layout switches 5 tabs, filters transactions, and logs out',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(FakeServiceRepository());
    Get.put<OrderRepository>(FakeOrderRepository());
    final controller = Get.put<AuthController>(
      AuthController(
        authService: fakeAuth,
        userProfileService: profileService,
      ),
      permanent: true,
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

    expect(find.text('Pak Budi'), findsOneWidget);
    expect(find.text('Ringkasan Pendapatan (Demo)'), findsOneWidget);

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Manajemen Pesanan'), findsOneWidget);
    expect(find.text('LK-ORD101'), findsOneWidget);

    await tester.tap(find.text('Layanan'));
    await tester.pumpAndSettle();
    expect(find.text('Manajemen Layanan'), findsOneWidget);

    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Pendapatan Lunas (Demo)'), findsOneWidget);
    expect(find.text('Cuci Setrika Reguler'), findsWidgets);
    await tester.tap(find.textContaining('LK-2026-101').first);
    await tester.pumpAndSettle();
    expect(find.text('Detail Transaksi'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Owner'), findsOneWidget);
    expect(find.text('Role: Owner'), findsOneWidget);

    await tester.ensureVisible(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets(
      'Customer logout returns to Login and phone TextField remains usable across cycles',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(FakeServiceRepository());
    Get.put<OrderRepository>(FakeOrderRepository());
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

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '081234567890');
    await tester.pump();
    expect(controller.phoneController.text, '081234567890');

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

    expect(find.text('Ringkasan Pendapatan (Demo)'), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '089876543210');
    await tester.pump();
    expect(controller.phoneController.text, '089876543210');
  });

  testWidgets('Owner Services tab handles empty state cleanly', (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    final emptyRepo = FakeServiceRepository(initialServices: const []);
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(emptyRepo);
    Get.put<OrderRepository>(FakeOrderRepository(initialOrders: const []));
    final controller = Get.put<AuthController>(
      AuthController(
        authService: fakeAuth,
        userProfileService: profileService,
      ),
      permanent: true,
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

    await tester.tap(find.text('Layanan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada layanan'), findsOneWidget);
    emptyRepo.dispose();
  });

  testWidgets('Offline fallback displays cache banner in Customer Tracking',
      (tester) async {
    final fakeAuth = _FakeAuthService(loggedIn: true);
    final profileService = UserProfileService();
    final fakeServiceRepo = FakeServiceRepository();
    final fakeOrderRepo = FakeOrderRepository(
      emitError: const OrderFailure('Koneksi terputus'),
      cachedOrders: [
        OrderModel(
          id: 'ord_cust_1',
          orderNumber: 'LK-ORD101',
          customerId: 'cust_1',
          customerName: 'Siti',
          customerPhone: '+6281234567890',
          serviceId: 'srv_1',
          serviceName: 'Cuci Kering Lipat',
          pricePerKg: 6000,
          estimatedWeight: 3.0,
          estimatedPrice: 18000,
          notes: '',
          orderStatus: OrderStatus.pendingConfirmation,
          paymentStatus: PaymentStatus.unpaid,
          createdAt: DateTime(2026, 12, 23, 10, 0),
        ),
      ],
    );
    Get.put<AuthService>(fakeAuth);
    Get.put<UserProfileService>(profileService);
    Get.put<ServiceRepository>(fakeServiceRepo);
    Get.put<OrderRepository>(fakeOrderRepo);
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

    await tester.tap(find.text('Tracking'));
    await tester.pumpAndSettle();

    expect(find.text('Data tersimpan — Mode Offline'), findsOneWidget);
    expect(find.text('LK-ORD101'), findsOneWidget);

    fakeServiceRepo.dispose();
    fakeOrderRepo.dispose();
  });
}
