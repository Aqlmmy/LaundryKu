import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryku/data/services/auth_service.dart';

void main() {
  group('AuthService error mapping', () {
    test('maps common FirebaseAuthException codes to friendly messages', () {
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(code: 'invalid-phone-number'),
        ),
        contains('Nomor HP tidak valid'),
      );
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(code: 'too-many-requests'),
        ),
        contains('Terlalu banyak permintaan OTP'),
      );
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(code: 'invalid-verification-code'),
        ),
        contains('Kode OTP yang Anda masukkan salah'),
      );
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(code: 'session-expired'),
        ),
        contains('kedaluwarsa'),
      );
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(code: 'network-request-failed'),
        ),
        contains('Koneksi internet bermasalah'),
      );
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(
            code: 'operation-not-allowed',
            message:
                'SMS unable to be sent until this region enabled by the app developer.',
          ),
        ),
        contains('SMS region policy'),
      );
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(code: 'operation-not-allowed'),
        ),
        contains('Phone Authentication belum diaktifkan'),
      );
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(code: 'app-not-authorized'),
        ),
        contains('belum diotorisasi'),
      );
      expect(
        AuthService.mapFirebaseAuthException(
          FirebaseAuthException(code: 'invalid-app-credential'),
        ),
        contains('Kredensial verifikasi aplikasi tidak valid'),
      );
    });
  });

  group('AuthService without Firebase initialization', () {
    test('reports not logged in and returns friendly error on sendOtp',
        () async {
      final authService = AuthService();
      expect(authService.isLoggedIn, isFalse);
      expect(authService.currentUser, isNull);

      String? receivedError;
      await authService.sendOtp(
        phoneNumber: '+6281234567890',
        onCodeSent: (_, __) {},
        onError: (message) => receivedError = message,
      );

      expect(receivedError, contains('Konfigurasi Firebase belum tersedia'));
    });

    test('throws AuthFailure on verifyOtp when Firebase unconfigured',
        () async {
      final authService = AuthService();
      expect(
        () => authService.verifyOtp(verificationId: 'id', smsCode: '123456'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });
}
