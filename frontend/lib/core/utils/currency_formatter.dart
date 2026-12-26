import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _idr = NumberFormat.decimalPattern('id_ID');

  static String format(int amount, {bool hidden = false}) {
    if (hidden) return 'Rp •••••••';
    return 'Rp ${_idr.format(amount)}';
  }

  static String formatSigned(int amount, {required bool isIncome, bool hidden = false}) {
    if (hidden) return 'Rp •••••••';
    final prefix = isIncome ? '+' : '-';
    return '$prefix${format(amount)}';
  }
}
