import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _vndFormatter = NumberFormat.currency(
    locale: 'vi_VN',
    symbol: 'VNĐ',
  );

  /// Dùng cho int
  static String formatInt(int value) {
    return _vndFormatter.format(value);
  }

  /// Dùng cho String (trường hợp Firebase trả về string)
  static String formatString(String value) {
    final number = int.tryParse(value) ?? 0;
    return _vndFormatter.format(number);
  }

  /// Dùng cho dynamic (an toàn nhất)
  static String format(dynamic value) {
    if (value == null) return '0 VNĐ';

    if (value is int) return formatInt(value);
    if (value is double) return _vndFormatter.format(value.toInt());
    if (value is String) return formatString(value);

    return '0 VNĐ';
  }
}
