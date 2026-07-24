// lib/features/orders/presentation/screens/checkout_screen.dart
// NATIV — Luxury Checkout
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/whatsapp_config.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});
  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final cart    = ref.read(cartProvider);
    final total   = ref.read(cartProvider.notifier).total;
    final service = ref.read(placeOrderProvider);
    try {
      // 1. حفظ الطلب
      final result = await service.placeOrder(
        customerName:  _nameCtrl.text.trim(),
        customerPhone: _phoneCtrl.text.trim(),
        items: cart,
        total: total,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );

      // 2. بناء رسالة واتساب
      final message = WhatsAppConfig.buildOrderMessage(
        customerName: _nameCtrl.text.trim(),
        items: cart,
        total: total,
        notes: _notesCtrl.text.trim(),
      );

      // 3. فتح واتساب
      final uri = Uri.parse(
          'https://wa.me/${WhatsAppConfig.businessPhone}?text=${Uri.encodeComponent(message)}');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }

      // 4. تفريغ السلة
      ref.read(cartProvider.notifier).clearCart();

      // ✅ Fix: تحقق من mounted قبل showDialog
      if (mounted) {
        _showSuccess(result['data']?['id']?.toString() ?? 'تم');
      }

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: NativColors.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ✅ Fix: مش arrow function + if (!mounted) + dialogContext منفصل
  void _showSuccess(String orderId) {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: NativColors.blackCard,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: NativColors.blackBorder, width: 0.5)),
        child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                      color: NativColors.gold.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: NativColors.gold.withOpacity(0.3), width: 0.5)),
                  child: const Icon(Icons.check, color: NativColors.gold, size: 28)),
              const SizedBox(height: 20),
              const Text('تم إرسال طلبك!',
                  style: TextStyle(color: NativColors.cream, fontSize: 18,
                      fontWeight: FontWeight.w300, letterSpacing: 1)),
              const SizedBox(height: 8),
              Text('رقم الطلب: #$orderId',
                  style: const TextStyle(color: NativColors.creamDim, fontSize: 12)),
              const SizedBox(height: 6),
              const Text('سنتواصل معك قريباً عبر واتساب',
                  style: TextStyle(color: NativColors.creamMuted, fontSize: 13),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              GestureDetector(
                  onTap: () {
                    // ✅ Fix: استخدم dialogContext للـ pop + تحقق من mounted
                    Navigator.pop(dialogContext);
                    if (mounted) context.go(RouteNames.home);
                  },
                  child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                          color: NativColors.gold,
                          borderRadius: BorderRadius.circular(10)),
                      child: const Center(
                          child: Text('العودة للمتجر',
                              style: TextStyle(color: NativColors.black,
                                  fontWeight: FontWeight.w600, letterSpacing: 1))))),
            ])),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart  = ref.watch(cartProvider);
    final total = ref.read(cartProvider.notifier).total;

    return Scaffold(
      backgroundColor: NativColors.black,
      appBar: AppBar(
        backgroundColor: NativColors.black,
        title: const Text('تأكيد الطلب',
            style: TextStyle(color: NativColors.cream, fontSize: 14,
                letterSpacing: 4, fontWeight: FontWeight.w300)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(20), children: [

          // ── Order Summary ─────────────────────────────
          Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: NativColors.blackCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: NativColors.gold.withOpacity(0.2), width: 0.5)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('ملخص الطلب',
                    style: TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 3)),
                const SizedBox(height: 14),
                ...cart.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Expanded(child: Text('${item.product.name} × ${item.quantity}',
                          style: const TextStyle(color: NativColors.creamMuted, fontSize: 13),
                          overflow: TextOverflow.ellipsis)),
                      Text('${item.totalPrice.toStringAsFixed(0)} ج',
                          style: const TextStyle(color: NativColors.cream, fontSize: 13)),
                    ]))),
                Container(margin: const EdgeInsets.symmetric(vertical: 10),
                    height: 0.5, color: NativColors.blackBorder),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('الإجمالي',
                      style: TextStyle(color: NativColors.cream, fontSize: 15, fontWeight: FontWeight.w500)),
                  Text('${total.toStringAsFixed(0)} جنيه',
                      style: const TextStyle(color: NativColors.goldLight, fontSize: 18, fontWeight: FontWeight.w300)),
                ]),
              ])),
          const SizedBox(height: 28),

          // ── Fields ────────────────────────────────────
          const Text('بيانات التوصيل',
              style: TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 3)),
          const SizedBox(height: 14),
          TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: NativColors.cream),
              decoration: const InputDecoration(
                  labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'الاسم مطلوب' : null),
          const SizedBox(height: 14),
          TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: NativColors.cream),
              decoration: const InputDecoration(
                  labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone_outlined)),
              validator: (v) =>
              v == null || v.trim().length < 10 ? 'رقم غير صحيح' : null),
          const SizedBox(height: 14),
          TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              style: const TextStyle(color: NativColors.cream),
              decoration: const InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  hintText: 'العنوان أو أي تفاصيل...',
                  prefixIcon: Icon(Icons.note_outlined))),
          const SizedBox(height: 32),

          // ── Send Button ────────────────────────────────
          GestureDetector(
            onTap: _loading ? null : _send,
            child: Container(
                height: 54,
                decoration: BoxDecoration(
                    color: _loading ? NativColors.goldDark : NativColors.gold,
                    borderRadius: BorderRadius.circular(10)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  if (_loading)
                    const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: NativColors.black))
                  else ...[
                    const FaIcon(FontAwesomeIcons.whatsapp, color: NativColors.black, size: 20),
                    const SizedBox(width: 10),
                    const Text('إرسال عبر واتساب',
                        style: TextStyle(color: NativColors.black, fontSize: 15,
                            fontWeight: FontWeight.w600, letterSpacing: 1)),
                  ],
                ])),
          ),
        ]),
      ),
    );
  }
}