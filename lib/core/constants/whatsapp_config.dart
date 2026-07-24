class WhatsAppConfig {
  WhatsAppConfig._();

  static const String businessPhone = '201143621765';

  // رسالة الطلب الجديد (للعميل)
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
      buffer.writeln('  • ${item.product.name} × ${item.quantity} — ${item.product.price} ج');
    }
    buffer.writeln('─────────────────────');
    buffer.writeln('💰 الإجمالي: ${total.toStringAsFixed(0)} جنيه');
    if (notes != null && notes.isNotEmpty) buffer.writeln('📝 ملاحظات: $notes');
    buffer.writeln('\nشكراً لطلبك! سنتواصل معك قريباً ✅');
    return buffer.toString();
  }

  // ✅ رسالة تحديث الحالة (للأدمن يبعتها للعميل)
  static String buildStatusUpdateMessage({
    required String customerName,
    required String orderId,
    required String statusLabel,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('🔔 *تحديث بخصوص طلبك من NATIV*');
    buffer.writeln('─────────────────────');
    buffer.writeln('أهلاً $customerName،');
    buffer.writeln('نود إبلاغك بأن حالة طلبك رقم *#$orderId* أصبحت الآن:');
    buffer.writeln('\n📍 *[ $statusLabel ]*');
    buffer.writeln('\n─────────────────────');
    buffer.writeln('شكراً لثقتك بنا! 🙏✨');
    return buffer.toString();
  }
}
