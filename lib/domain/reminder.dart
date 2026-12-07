import '../core/phone.dart';

/// WhatsApp universal link. Digits only, no "+".
Uri whatsappUri(String phone, String message) =>
    Uri.parse('https://wa.me/${phoneDigits(phone)}?text=${Uri.encodeComponent(message)}');

/// iOS Messages: `sms:<number>&body=<text>` (iOS accepts "&body", not "?body").
Uri smsUri(String phone, String message) {
  final plus = phone.trim().startsWith('+') ? '+' : '';
  return Uri.parse('sms:$plus${phoneDigits(phone)}&body=${Uri.encodeComponent(message)}');
}
