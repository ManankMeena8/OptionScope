import 'package:intl/intl.dart';

abstract final class Formatters {
  static final NumberFormat _price = NumberFormat('#,##0.00');
  static final NumberFormat _compact = NumberFormat.compact();
  static final NumberFormat _percent = NumberFormat('+#,##0.00%;-#,##0.00%');
  static final NumberFormat _ratio = NumberFormat('0.0000');

  static String price(num? value, {String fallback = '—'}) {
    if (value == null) return fallback;
    return _price.format(value);
  }

  static String compact(num? value, {String fallback = '—'}) {
    if (value == null) return fallback;
    return _compact.format(value);
  }

  static String percent(num? value, {bool alreadyRatio = false}) {
    if (value == null) return '—';
    final ratio = alreadyRatio ? value : value / 100;
    return _percent.format(ratio);
  }

  static String change(num? value) {
    if (value == null) return '—';
    final prefix = value > 0 ? '+' : '';
    return '$prefix${_price.format(value)}';
  }

  static String pcr(num? value) {
    if (value == null) return '—';
    return _ratio.format(value);
  }

  static String ticker(String? value) {
    if (value == null || value.trim().isEmpty) return '—';
    return value.trim().toUpperCase();
  }
}
