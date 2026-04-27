class WhatsAppConfig {
  WhatsAppConfig._(); // منع الـ instantiation — SOLID: Single Responsibility

  // ← غيّر الرقم ده لرقم واتساب البيزنس بتاعك (مع كود الدولة، بدون +)
  static const String businessPhone = '201001234567';

  static String buildOrderMessage({
    required String customerName,
    required List<Map<String, dynamic>> items,
    required double total,
    String? notes,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('🛍️ *طلب جديد من متجر الملابس*');
    buffer.writeln('─────────────────────');
    buffer.writeln('👤 الاسم: $customerName');
    buffer.writeln('📦 المنتجات:');

    for (final item in items) {
      buffer.writeln('  • ${item['name']} × ${item['qty']} — ${item['price']} جنيه');
    }

    buffer.writeln('─────────────────────');
    buffer.writeln('💰 الإجمالي: ${total.toStringAsFixed(2)} جنيه');

    if (notes != null && notes.isNotEmpty) {
      buffer.writeln('📝 ملاحظات: $notes');
    }

    buffer.writeln('\nشكراً لطلبك! سنتواصل معك قريباً ✅');
    return buffer.toString();
  }
}