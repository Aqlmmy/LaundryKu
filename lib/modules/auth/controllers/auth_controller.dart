import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/local_database_service.dart';
import '../../../data/services/user_profile_service.dart';
import '../../../shared/helpers/validators.dart';
import '../../customer/controllers/customer_booking_controller.dart';
import '../../customer/controllers/customer_history_controller.dart';
import '../../customer/controllers/customer_main_controller.dart';
import '../../customer/controllers/customer_tracking_controller.dart';
import '../../owner/controllers/owner_dashboard_controller.dart';
import '../../owner/controllers/owner_main_controller.dart';
import '../../owner/controllers/owner_orders_controller.dart';
import '../../owner/controllers/owner_services_controller.dart';
import '../../owner/controllers/owner_transactions_controller.dart';

/// Controller autentikasi nomor HP, OTP, dan sesi berbasis role.
class AuthController extends GetxController {
  AuthController({
    required AuthService authService,
    required UserProfileService userProfileService,
  })  : _authService = authService,
        _userProfileService = userProfileService;

  final AuthService _authService;
  final UserProfileService _userProfileService;

  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString formattedPhone = ''.obs;
  final RxInt resendSeconds = 0.obs;
  final Rxn<UserModel> currentUserProfile = Rxn<UserModel>();

  String _verificationId = '';
  int? _resendToken;
  Timer? _resendTimer;

  bool get isLoggedIn => _authService.isLoggedIn;
  UserRole? get currentUserRole => currentUserProfile.value?.role;

  String get currentUserPhone =>
      currentUserProfile.value?.phoneNumber ??
      _authService.currentUser?.phoneNumber ??
      formattedPhone.value;

  String get targetRouteForRole => currentUserRole == UserRole.owner
      ? AppRoutes.ownerDashboard
      : AppRoutes.customerHome;

  @override
  void onClose() {
    _resendTimer?.cancel();
    phoneController.dispose();
    otpController.dispose();
    super.onClose();
  }

  /// Memeriksa sesi login yang tersimpan, memuat profil Firestore, lalu mengarahkan sesuai role.
  Future<void> checkAuthSession() async {
    final user = _authService.currentUser;
    if (user == null) {
      return;
    }
    await _loadProfileAndNavigate(user);
  }

  /// Memvalidasi nomor HP dan mengirim OTP ke Firebase.
  Future<void> sendOtp({bool isResend = false}) async {
    errorMessage.value = '';

    final rawPhone = isResend ? formattedPhone.value : phoneController.text;
    final phoneError = Validators.validateIndonesianPhone(rawPhone);
    if (phoneError != null) {
      errorMessage.value = phoneError;
      _showFeedback(
        title: 'Nomor HP belum valid',
        message: phoneError,
        isError: true,
      );
      return;
    }

    final internationalPhone = Validators.normalizeToInternational(rawPhone);
    formattedPhone.value = internationalPhone;
    isLoading.value = true;

    await _authService.sendOtp(
      phoneNumber: internationalPhone,
      forceResendingToken: isResend ? _resendToken : null,
      onCodeSent: (verificationId, resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        isLoading.value = false;
        _startResendCountdown();

        if (!isResend) {
          otpController.clear();
          Get.toNamed(AppRoutes.otp);
        } else {
          _showFeedback(
            title: 'OTP dikirim ulang',
            message: 'Kode OTP baru telah dikirim ke $internationalPhone.',
          );
        }
      },
      onAutoVerified: (credential) async {
        try {
          final userCredential =
              await _authService.signInWithCredential(credential);
          final user = userCredential.user ?? _authService.currentUser;
          if (user == null) {
            isLoading.value = false;
            const msg = 'Data akun tidak ditemukan setelah verifikasi.';
            errorMessage.value = msg;
            _showFeedback(
              title: 'Verifikasi gagal',
              message: msg,
              isError: true,
            );
            return;
          }
          _resendTimer?.cancel();
          await _loadProfileAndNavigate(user);
        } on AuthFailure catch (e) {
          isLoading.value = false;
          errorMessage.value = e.message;
          _showFeedback(
            title: 'Verifikasi gagal',
            message: e.message,
            isError: true,
          );
        }
      },
      onError: (message) {
        isLoading.value = false;
        errorMessage.value = message;
        _showFeedback(
          title: 'Gagal mengirim OTP',
          message: message,
          isError: true,
        );
      },
    );
  }

  /// Memverifikasi kode OTP 6 digit yang dimasukkan pengguna.
  Future<void> verifyOtp() async {
    errorMessage.value = '';

    final otpCode = otpController.text.trim();
    final otpError = Validators.validateOtp(otpCode);
    if (otpError != null) {
      errorMessage.value = otpError;
      _showFeedback(
        title: 'Kode OTP belum valid',
        message: otpError,
        isError: true,
      );
      return;
    }

    if (_verificationId.isEmpty) {
      const msg = 'Sesi verifikasi tidak ditemukan. Silakan kirim ulang OTP.';
      errorMessage.value = msg;
      _showFeedback(
        title: 'Sesi tidak valid',
        message: msg,
        isError: true,
      );
      return;
    }

    isLoading.value = true;
    try {
      final userCredential = await _authService.verifyOtp(
        verificationId: _verificationId,
        smsCode: otpCode,
      );
      final user = userCredential.user ?? _authService.currentUser;
      if (user == null) {
        isLoading.value = false;
        const msg = 'Data akun tidak ditemukan setelah verifikasi.';
        errorMessage.value = msg;
        _showFeedback(
          title: 'Verifikasi gagal',
          message: msg,
          isError: true,
        );
        return;
      }

      _resendTimer?.cancel();
      await _loadProfileAndNavigate(user);
    } on AuthFailure catch (e) {
      isLoading.value = false;
      errorMessage.value = e.message;
      _showFeedback(
        title: 'Verifikasi gagal',
        message: e.message,
        isError: true,
      );
    }
  }

  Future<void> _loadProfileAndNavigate(User user) async {
    isLoading.value = true;
    try {
      final profile = await _userProfileService.getOrCreateProfile(
        uid: user.uid,
        phoneNumber: user.phoneNumber ?? formattedPhone.value,
      );
      currentUserProfile.value = profile;
      isLoading.value = false;
      Get.offAllNamed(targetRouteForRole);
    } on UserProfileFailure catch (e) {
      isLoading.value = false;
      errorMessage.value = e.message;
      _showFeedback(
        title: 'Gagal memuat profil',
        message: e.message,
        isError: true,
      );
    }
  }

  /// Mengeluarkan pengguna dari sesi login, menghapus state, dan kembali ke Login.
  Future<void> logout() async {
    isLoading.value = true;
    try {
      await _authService.signOut();
      _clearSessionControllers();
      if (Get.isRegistered<LocalDatabaseService>()) {
        await Get.find<LocalDatabaseService>().clearAllCache();
      }
      currentUserProfile.value = null;
      phoneController.clear();
      otpController.clear();
      formattedPhone.value = '';
      errorMessage.value = '';
      _verificationId = '';
      _resendToken = null;
      _resendTimer?.cancel();
      resendSeconds.value = 0;
      isLoading.value = false;
      Get.offAllNamed(AppRoutes.login);
    } on AuthFailure catch (e) {
      isLoading.value = false;
      _showFeedback(
        title: 'Gagal keluar',
        message: e.message,
        isError: true,
      );
    }
  }

  /// Menghapus controller modul Customer/Owner agar stream dibatalkan saat logout.
  void _clearSessionControllers() {
    _deleteIfRegistered<CustomerMainController>();
    _deleteIfRegistered<CustomerBookingController>();
    _deleteIfRegistered<CustomerTrackingController>();
    _deleteIfRegistered<CustomerHistoryController>();
    _deleteIfRegistered<OwnerMainController>();
    _deleteIfRegistered<OwnerDashboardController>();
    _deleteIfRegistered<OwnerOrdersController>();
    _deleteIfRegistered<OwnerServicesController>();
    _deleteIfRegistered<OwnerTransactionsController>();
  }

  void _deleteIfRegistered<T extends GetxController>() {
    if (Get.isRegistered<T>()) {
      Get.delete<T>(force: true);
    }
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    resendSeconds.value = 60;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value <= 1) {
        resendSeconds.value = 0;
        timer.cancel();
      } else {
        resendSeconds.value--;
      }
    });
  }

  void _showFeedback({
    required String title,
    required String message,
    bool isError = false,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: isError ? AppColors.surface : AppColors.primaryLight,
      colorText: isError ? AppColors.danger : AppColors.primaryDark,
      margin: const EdgeInsets.all(16),
    );
  }
}
