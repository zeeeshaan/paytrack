class MoneyFormatter {
  const MoneyFormatter._();

  static const Map<String, String> currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'PKR': 'Rs ',
    'CAD': 'C\$',
    'AUD': 'A\$',
    'INR': '₹',
    'JPY': '¥',
    'SGD': 'S\$',
    'AED': 'AED ',
  };

  static String format(double value, String currencyCode) {
    final symbol = currencySymbols[currencyCode.toUpperCase()] ??
        currencySymbols[currencyCode] ??
        currencyCode;
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();

    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }

    return '$symbol${buffer.toString()}.${parts[1]}';
  }

  static double parse(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
