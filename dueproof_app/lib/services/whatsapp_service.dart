import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  String reminderMessage({
    required String language,
    required String partyName,
    required double amount,
    required String dueDate,
    required String shopName,
    required String upiId,
  }) {
    final pending = amount.toStringAsFixed(
      amount == amount.roundToDouble() ? 0 : 2,
    );
    switch (language) {
      case 'mr':
        return 'नमस्कार $partyName जी,\n'
            '₹$pending बाकी आहे (देय तारीख: $dueDate).\n'
            'कृपया मिळेल तेव्हा पेमेंट करा.\n'
            'UPI: $upiId\n'
            '$shopName';
      case 'en':
        return 'Namaste $partyName,\n'
            'A payment of ₹$pending is pending (due: $dueDate).\n'
            'Please pay when convenient.\n'
            'UPI: $upiId\n'
            '$shopName';
      default:
        return 'नमस्ते $partyName जी,\n'
            '₹$pending पैसे बाकी हैं (देय तारीख: $dueDate).\n'
            'कृपया सुविधा होने पर चुका दें.\n'
            'UPI: $upiId\n'
            '$shopName';
    }
  }

  String thankYouMessage({
    required String language,
    required String partyName,
    required double amount,
    required String shopName,
  }) {
    final received = amount.toStringAsFixed(
      amount == amount.roundToDouble() ? 0 : 2,
    );
    switch (language) {
      case 'mr':
        return 'धन्यवाद $partyName जी! ₹$received मिळाले. $shopName';
      case 'en':
        return 'Thank you $partyName! ₹$received received. $shopName';
      default:
        return 'धन्यवाद $partyName जी! ₹$received मिल गए. $shopName';
    }
  }

  Future<void> openWhatsApp({
    required String phone,
    required String message,
  }) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final normalized = digits.length == 10 ? '91$digits' : digits;
    final uri = Uri.parse(
      'https://wa.me/$normalized?text=${Uri.encodeComponent(message)}',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> shareQrImage(String qrPath, String message) async {
    await SharePlus.instance.share(
      ShareParams(
        text: message,
        files: [XFile(qrPath)],
      ),
    );
  }
}
