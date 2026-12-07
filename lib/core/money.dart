import 'dart:math';

import 'package:intl/intl.dart';

int currencyDigits(String code) =>
    NumberFormat.simpleCurrency(name: code).decimalDigits ?? 2;

String formatMoney(int minor, String currencyCode, {String? locale}) {
  final f = NumberFormat.simpleCurrency(locale: locale, name: currencyCode);
  return f.format(minor / pow(10, f.decimalDigits ?? 2));
}

/// Parses user input like "12.5", "12,50", "1 200" into minor units.
/// Returns null for empty, invalid, too many decimals or non-positive values.
int? parseMinor(String input, int digits) {
  final s = input.replaceAll(RegExp(r'[\s ]'), '').replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d*)?$').hasMatch(s)) return null;
  final parts = s.split('.');
  final frac = parts.length > 1 ? parts[1] : '';
  if (frac.length > digits) return null;
  final minor = int.parse(parts[0]) * pow(10, digits).toInt() +
      (frac.isEmpty ? 0 : int.parse(frac.padRight(digits, '0')));
  return minor > 0 ? minor : null;
}

String defaultCurrencyFor(String locale) {
  try {
    return NumberFormat.simpleCurrency(locale: locale).currencyName ?? 'USD';
  } catch (_) {
    return 'USD';
  }
}

const commonCurrencies = [
  'USD', 'EUR', 'GBP', 'CHF', 'TRY', 'AZN', 'AED', 'SAR', 'INR', 'PKR',
  'NGN', 'KES', 'ZAR', 'EGP', 'MAD', 'BRL', 'MXN', 'IDR', 'PHP', 'CAD', 'AUD', 'JPY',
];
