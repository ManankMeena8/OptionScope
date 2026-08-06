abstract final class Validators {
  static final RegExp _tickerPattern = RegExp(r'^[A-Za-z0-9.^&=-]{1,15}$');

  static String? ticker(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter a ticker symbol';
    }
    final normalized = value.trim().toUpperCase();
    if (!_tickerPattern.hasMatch(normalized)) {
      return 'Invalid ticker format';
    }
    return null;
  }

  static String normalizeTicker(String value) => value.trim().toUpperCase();
}
