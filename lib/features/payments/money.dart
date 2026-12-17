/// Rupees from paise with Indian digit grouping (₹1,03,000), showing paise only when there
/// are any. Credits read "-₹160".
String formatPaise(int paise) {
  final absolute = paise.abs();
  final digits = (absolute ~/ 100).toString();
  var grouped = digits;
  if (digits.length > 3) {
    final rest = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      final positionFromEnd = rest.length - i;
      buffer.write(rest[i]);
      if (positionFromEnd > 1 && positionFromEnd.isOdd) buffer.write(',');
    }
    grouped = '$buffer,${digits.substring(digits.length - 3)}';
  }
  final remainder = absolute % 100;
  final fraction = remainder == 0
      ? ''
      : '.${remainder.toString().padLeft(2, '0')}';
  return '${paise < 0 ? '-' : ''}₹$grouped$fraction';
}

/// "Ironing × 5". Quantities arrive as numbers, so 5.0 must not print as "5.0".
String withQuantity(String description, num quantity) {
  if (quantity == 1) return description;
  final text = quantity == quantity.roundToDouble()
      ? quantity.round().toString()
      : quantity.toString();
  return '$description × $text';
}
