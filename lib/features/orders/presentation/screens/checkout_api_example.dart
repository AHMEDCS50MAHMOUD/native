
// ============================================================
// مثال عملي: استخدام الـ API في Checkout بدل WhatsApp مباشرة
// lib/features/orders/presentation/screens/checkout_api_example.dart
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';


import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/whatsapp_config.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_providers.dart';
import '../../../../core/router/app_router_final.dart';


class CheckoutApiScreen extends ConsumerStatefulWidget {
  const CheckoutApiScreen({super.key});

  @override
  ConsumerState<CheckoutApiScreen> createState() =>
      _CheckoutApiScreenState();
}

class _CheckoutApiScreenState extends ConsumerState<CheckoutApiScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _nameCtrl   = TextEditingController();
  final _phoneCtrl  = TextEditingController();
  final _notesCtrl  = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final cart     = ref.read(cartProvider);
    final total    = ref.read(cartProvider.notifier).total;
    final orderDs  = ref.read(apiOrderDsProvider);

    try {
      // 1. بعت الأوردر للـ API
      final result = await orderDs.createOrder(
        customerName:  _nameCtrl.text.trim(),
        customerPhone: _phoneCtrl.text.trim(),
        items: cart.map((e) => {
          'productId': e.product.id,
          'name':      e.product.name,
          'qty':       e.quantity,
          'price':     e.product.price,
        }).toList(),
        totalAmount: total,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );

      // 2. افتح واتساب بالرسالة الجاهزة من الـ API
      final whatsappMsg = result['whatsappMessage'] as String?;
      if (whatsappMsg != null) {
        final encoded = Uri.encodeComponent(whatsappMsg);
        final uri = Uri.parse(
            'https://wa.me/${WhatsAppConfig.businessPhone}?text=$encoded');
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }

      // 3. فرّغ السلة وروّح للـ Home
      ref.read(cartProvider.notifier).clearCart();

      if (mounted) {
        _showSuccessDialog(result['data']?['id']?.toString() ?? '');
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSuccessDialog(String orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.check_circle,
            color: Color(0xFF25D366), size: 56),
        title: const Text('تم إرسال طلبك!',
            textAlign: TextAlign.center),
        content: Text(
          'رقم طلبك: #$orderId\nسنتواصل معك قريباً ✅',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              context.go(RouteNames.home);
            },
            style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 46)),
            child: const Text('العودة للرئيسية'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart  = ref.watch(cartProvider);
    final total = ref.read(cartProvider.notifier).total;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.confirmOrder)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Order summary
            _buildOrderSummary(cart, total, context),
            const SizedBox(height: 24),

            TextFormField(
              controller: _nameCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'الاسم',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'الاسم مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) => v == null || v.trim().length < 10
                  ? 'رقم غير صحيح'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                prefixIcon: Icon(Icons.note_outlined),
              ),
            ),
            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: _loading ? null : _sendOrder,
              icon: _loading
                  ? const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.chat, size: 20),
              label: const Text(AppStrings.sendOrder,
                  style: TextStyle(fontSize: 15)),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                backgroundColor: const Color(0xFF25D366),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(cart, double total, BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceVariant.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ملخص الطلب',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const Divider(height: 16),
          ...cart.map((item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${item.product.name} × ${item.quantity}',
                    style: const TextStyle(fontSize: 13)),
                Text('${item.totalPrice.toStringAsFixed(0)} جنيه',
                    style: const TextStyle(fontSize: 13)),
              ],
            ),
          )),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('الإجمالي',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${total.toStringAsFixed(2)} جنيه',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: cs.primary)),
            ],
          ),
        ],
      ),
    );
  }
}
