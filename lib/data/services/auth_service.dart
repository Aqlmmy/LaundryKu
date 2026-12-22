import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'firebase_service.dart';

/// Exception khusus autentikasi dengan pesan ramah pengguna.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service yang menangani Firebase Phone Authentication (OTP) dan sesi user.
class AuthService {
  AuthService({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  final FirebaseService _firebaseService;

  static const String _unconfiguredMessage =
      'Konfigurasi Firebase belum tersedia. Lengkapi pengaturan Firebase terlebih dahulu.';

  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Mengembalikan user Firebase yang sedang login, atau null jika belum login.
  User? get currentUser {
    if (!_firebaseService.isInitialized) return null;
    return _auth.currentUser;
  }

  /// Memeriksa apakah pengguna memiliki sesi login aktif.
  bool get isLoggedIn => currentUser != null;

  /// Mengirim kode OTP ke nomor HP berformat internasional (+62...).
  Future<void> sendOtp({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String message) onError,
    void Function(PhoneAuthCredential credential)? onAutoVerified,
    int? forceResendingToken,
  }) async {
    if (!_firebaseService.isInitialized) {
      debugPrint(
        'AuthService.sendOtp: dibatalkan karena FirebaseService.isInitialized == false',
      );
      onError(_unconfiguredMessage);
      return;
    }

    try {
      debugPrint('AuthService.sendOtp: memulai verifyPhoneNumber');
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        forceResendingToken: forceResendingToken,
        verificationCompleted: (credential) {
          debugPrint('AuthService.sendOtp: verificationCompleted dipanggil');
          onAutoVerified?.call(credential);
        },
        verificationFailed: (exception) {
          _logFirebaseAuthException('sendOtp.verificationFailed', exception);
          onError(mapFirebaseAuthException(exception));
        },
        codeSent: (verificationId, resendToken) {
          debugPrint('AuthService.sendOtp: codeSent berhasil diterima');
          onCodeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (_) {
          debugPrint('AuthService.sendOtp: codeAutoRetrievalTimeout');
        },
      );
    } on FirebaseAuthException catch (e) {
      _logFirebaseAuthException('sendOtp', e);
      onError(mapFirebaseAuthException(e));
    } on SocketException catch (e) {
      debugPrint('AuthService.sendOtp: SocketException (${e.message})');
      onError(
        'Koneksi internet bermasalah. Periksa koneksi Anda dan coba lagi.',
      );
    } on TimeoutException {
      debugPrint('AuthService.sendOtp: TimeoutException');
      onError('Permintaan melebihi batas waktu. Silakan coba lagi.');
    } catch (e) {
      debugPrint('AuthService.sendOtp: unexpected error (${e.runtimeType})');
      onError('Gagal mengirim kode OTP. Silakan coba lagi.');
    }
  }

  /// Memverifikasi kode OTP menggunakan verificationId dari Firebase.
  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    if (!_firebaseService.isInitialized) {
      throw const AuthFailure(_unconfiguredMessage);
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      _logFirebaseAuthException('verifyOtp', e);
      throw AuthFailure(mapFirebaseAuthException(e));
    } on SocketException {
      throw const AuthFailure(
        'Koneksi internet bermasalah. Periksa koneksi Anda dan coba lagi.',
      );
    } catch (_) {
      throw const AuthFailure('Verifikasi OTP gagal. Silakan coba lagi.');
    }
  }

  /// Login langsung menggunakan PhoneAuthCredential (misal auto-verification).
  Future<UserCredential> signInWithCredential(
    PhoneAuthCredential credential,
  ) async {
    if (!_firebaseService.isInitialized) {
      throw const AuthFailure(_unconfiguredMessage);
    }

    try {
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      _logFirebaseAuthException('signInWithCredential', e);
      throw AuthFailure(mapFirebaseAuthException(e));
    } catch (_) {
      throw const AuthFailure('Verifikasi otomatis gagal. Silakan coba lagi.');
    }
  }

  /// Keluar dari sesi Firebase Authentication.
  Future<void> signOut() async {
    if (!_firebaseService.isInitialized) return;

    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      _logFirebaseAuthException('signOut', e);
      throw AuthFailure(mapFirebaseAuthException(e));
    } catch (_) {
      throw const AuthFailure('Gagal keluar dari akun. Silakan coba lagi.');
    }
  }

  /// Mencatat kode dan pesan error FirebaseAuthException secara aman tanpa data sensitif.
  static void _logFirebaseAuthException(
    String context,
    FirebaseAuthException exception,
  ) {
    final sanitizedMessage = (exception.message ?? 'no message').replaceAll(
      RegExp(r'\+?\d{6,}'),
      '[REDACTED_NUMBER]',
    );
    debugPrint(
      'AuthService.$context: FirebaseAuthException(code=${exception.code}, message=$sanitizedMessage)',
    );
  }

  /// Mengubah kode error FirebaseAuthException menjadi pesan ramah pengguna.
  static String mapFirebaseAuthException(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-phone-number':
        return 'Nomor HP tidak valid. Pastikan menggunakan format nomor Indonesia yang benar.';
      case 'too-many-requests':
      case 'quota-exceeded':
        return 'Terlalu banyak permintaan OTP. Silakan tunggu beberapa saat sebelum mencoba lagi.';
      case 'invalid-verification-code':
        return 'Kode OTP yang Anda masukkan salah. Periksa kembali SMS Anda.';
      case 'session-expired':
        return 'Kode OTP sudah kedaluwarsa. Silakan kirim ulang kode OTP baru.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan Anda dan coba lagi.';
      case 'operation-not-allowed':
        final rawMessage = (exception.message ?? '').toLowerCase();
        if (rawMessage.contains('region')) {
          return 'Pengiriman SMS OTP untuk wilayah Indonesia (+62) belum diaktifkan di Firebase Console (Authentication > Settings > SMS region policy).';
        }
        return 'Metode Phone Authentication belum diaktifkan di Firebase Console.';
      case 'app-not-authorized':
        return 'Aplikasi Android belum diotorisasi di Firebase Console. Periksa SHA-1/SHA-256 dan package name.';
      case 'missing-client-identifier':
        return 'Verifikasi perangkat gagal mengidentifikasi aplikasi. Periksa SHA-1/SHA-256 dan Google Play Services.';
      case 'invalid-app-credential':
        return 'Kredensial verifikasi aplikasi tidak valid. Periksa SHA-1/SHA-256 dan koneksi Google Play Services.';
      case 'captcha-check-failed':
        return 'Verifikasi reCAPTCHA gagal atau dibatalkan. Silakan coba lagi.';
      case 'web-context-cancelled':
        return 'Proses verifikasi dibatalkan oleh pengguna.';
      case 'user-disabled':
        return 'Akun ini sedang dinonaktifkan. Hubungi pengelola layanan.';
      default:
        return 'Verifikasi gagal (${exception.code}). Silakan periksa data Anda dan coba lagi.';
    }
  }
}
