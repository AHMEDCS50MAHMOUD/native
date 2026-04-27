// ============================================================
// lib/core/services/whatsapp_service.dart
// SOLID: Single Responsibility + Open/Closed (قابل للتوسع لـ API مستقبلاً)
// ============================================================
import 'package:url_launcher/url_launcher.dart';

abstract class IWhatsAppService {
  Future<bool> sendOrderMessage(String message);
}

// الـ implementation الحالية: واتساب عادي عبر رابط
class WhatsAppUrlService implements IWhatsAppService {
  final String _phoneNumber;

  const WhatsAppUrlService({required String phoneNumber})
      : _phoneNumber = phoneNumber;

  @override
  Future<bool> sendOrderMessage(String message) async {
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse('https://wa.me/$_phoneNumber?text=$encoded');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    }
    return false;
  }
}

// مستقبلاً: WhatsAppBusinessApiService implements IWhatsAppService
// بدون ما تغير أي كود تاني — Open/Closed Principle ✅