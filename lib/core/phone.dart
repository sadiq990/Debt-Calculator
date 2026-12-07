/// Accepts international format: optional +, 7–15 digits, spaces/dashes allowed.
bool isValidPhone(String input) {
  final s = input.trim();
  if (!RegExp(r'^\+?[\d\s\-()]+$').hasMatch(s)) return false;
  final digits = s.replaceAll(RegExp(r'\D'), '');
  return digits.length >= 7 && digits.length <= 15;
}

String phoneDigits(String input) => input.replaceAll(RegExp(r'\D'), '');
