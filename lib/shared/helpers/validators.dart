/// Kumpulan helper validasi dan normalisasi input dasar.
class Validators {
  Validators._();

  /// Membersihkan spasi dan tanda hubung pada nomor HP.
  static String cleanPhone(String value) {
    return value.replaceAll(RegExp(r'[\s\-]'), '').trim();
  }

  /// Memvalidasi nomor HP Indonesia (kosong atau format tidak sesuai).
  static String? validateIndonesianPhone(String? value) {
    final cleaned = cleanPhone(value ?? '');
    if (cleaned.isEmpty) {
      return 'Masukkan nomor HP terlebih dahulu.';
    }
    if (!RegExp(r'^(08|8|628|\+628)[0-9]{7,12}$').hasMatch(cleaned)) {
      return 'Gunakan format nomor Indonesia yang valid (contoh: 081234567890).';
    }
    return null;
  }

  /// Mengubah nomor HP Indonesia ke format internasional +62.
  static String normalizeToInternational(String rawPhone) {
    final cleaned = cleanPhone(rawPhone);
    if (cleaned.startsWith('+62')) {
      return cleaned;
    }
    if (cleaned.startsWith('62')) {
      return '+$cleaned';
    }
    if (cleaned.startsWith('0')) {
      return '+62${cleaned.substring(1)}';
    }
    return '+62$cleaned';
  }

  /// Memvalidasi kode OTP 6 digit.
  static String? validateOtp(String? value) {
    final cleaned = (value ?? '').trim();
    if (cleaned.isEmpty) {
      return 'Masukkan kode OTP terlebih dahulu.';
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(cleaned)) {
      return 'Kode OTP harus terdiri dari 6 digit angka.';
    }
    return null;
  }
}
