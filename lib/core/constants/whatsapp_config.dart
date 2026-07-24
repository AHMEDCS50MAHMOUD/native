class WhatsAppConfig {
  WhatsAppConfig._();

  // ✅ تم تحديث الرقم المطلوب
  static const String businessPhone = '201143621765';

  static String buildOrderMessage({
    required String customerName,
    required List<dynamic> items,
    required double total,
    String? notes,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('🛍️ *طلب جديد من NATIV*');
    buffer.writeln('─────────────────────');
    buffer.writeln('👤 الاسم: $customerName');
    buffer.writeln('📦 المنتجات:');

    for (final item in items) {
      // التعامل مع CartItem
      final name = item.product.name;
      final qty = item.quantity;
      final price = item.product.price;
      buffer.writeln('  • $name × $qty — $price ج');
    }

    buffer.writeln('─────────────────────');
    buffer.writeln('💰 الإجمالي: ${total.toStringAsFixed(0)} جنيه');

    if (notes != null && notes.isNotEmpty) {
      buffer.writeln('📝 ملاحظات: $notes');
    }

    buffer.writeln('\nشكراً لطلبك! سنتواصل معك قريباً ✅');
    return buffer.toString();
  }
}
