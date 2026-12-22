import 'package:intl/intl.dart';

/// Kumpulan helper pemformatan angka, mata uang, dan tanggal.
class Formatters {
  Formatters._();

  /// Memformat nominal angka menjadi format Rupiah tanpa bergantung pada locale init.
  static String rupiah(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp $buffer';
  }

  /// Memformat berat pakaian dalam kilogram (menghilangkan .0 jika bilangan bulat).
  static String weightKg(double weight) {
    if (weight == weight.roundToDouble()) {
      return '${weight.toInt()} kg';
    }
    return '${weight.toStringAsFixed(1)} kg';
  }

  /// Memformat tanggal dan jam secara ringkas.
  static String dateTime(DateTime date) {
    return DateFormat('dd MMM yyyy, HH:mm').format(date);
  }
}
