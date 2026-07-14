
class FormatAmount {
  FormatAmount._();
  static String formatAmount(String? value) {
    if (value == null || value.isEmpty) return "0.00";

    final parsed = double.tryParse(value) ?? 0.0;
    return parsed.toStringAsFixed(2);
  }
}
