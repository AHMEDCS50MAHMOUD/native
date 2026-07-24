// lib/features/orders/presentation/screens/orders_screen.dart
// NATIV — Luxury Orders Screen (Admin)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/whatsapp_config.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_theme.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersApiProvider);

    return Scaffold(
      backgroundColor: NativColors.black,
      appBar: AppBar(
        backgroundColor: NativColors.black,
        title: const Text('إدارة الطلبات', style: TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 4, fontWeight: FontWeight.w300)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: NativColors.gold, size: 20),
              onPressed: () => ref.invalidate(ordersApiProvider)),
        ],
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1)),
        error: (e, _) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.cloud_off_outlined, size: 48, color: NativColors.creamDim),
          const SizedBox(height: 12),
          const Text('تعذر تحميل الطلبات', style: TextStyle(color: NativColors.creamMuted)),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: () => ref.invalidate(ordersApiProvider), child: const Text('إعادة المحاولة')),
        ])),
        data: (orders) {
          if (orders.isEmpty) return const Center(child: Text('لا توجد طلبات حالياً', style: TextStyle(color: NativColors.creamDim)));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _OrderCard(order: orders[i], ref: ref),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final WidgetRef ref;
  const _OrderCard({required this.order, required this.ref});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _updating = false;

  static const _statusColors = {
    'pending':   Color(0xFFE09A4C),
    'confirmed': Color(0xFF4C7CE0),
    'shipped':   Color(0xFF9B4CE0),
    'delivered': NativColors.success,
    'cancelled': NativColors.error,
  };
  static const _statusLabels = {
    'pending':   'قيد الانتظار',
    'confirmed': 'تم التأكيد',
    'shipped':   'تم الشحن',
    'delivered': 'تم التسليم',
    'cancelled': 'ملغي',
  };

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _updating = true);
    try {
      await widget.ref.read(updateOrderStatusProvider).call(widget.order['id'].toString(), newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم تغيير الحالة إلى: ${_statusLabels[newStatus]} ✅'), backgroundColor: NativColors.blackCard),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: NativColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  // ✅ فتح واتساب لإبلاغ العميل
  Future<void> _notifyCustomerViaWhatsApp(String statusKey) async {
    final customerName = widget.order['customerName']?.toString() ?? 'عميلنا العزيز';
    final customerPhone = widget.order['customerPhone']?.toString() ?? '';
    final orderId = widget.order['id']?.toString() ?? '';
    final statusLabel = _statusLabels[statusKey] ?? statusKey;

    if (customerPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رقم هاتف العميل غير متوفر'), backgroundColor: NativColors.error),
      );
      return;
    }

    final message = WhatsAppConfig.buildStatusUpdateMessage(
      customerName: customerName,
      orderId: orderId,
      statusLabel: statusLabel,
    );

    // تنظيف رقم الهاتف (إزالة أي أصفار في البداية وإضافة 20)
    String cleanPhone = customerPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.startsWith('0')) cleanPhone = cleanPhone.substring(1);
    if (!cleanPhone.startsWith('20')) cleanPhone = '20$cleanPhone';

    final uri = Uri.parse('https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}');
    
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح واتساب'), backgroundColor: NativColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.order['status'] as String? ?? 'pending';
    final color  = _statusColors[status] ?? NativColors.creamDim;

    return Container(
      decoration: BoxDecoration(
          color: NativColors.blackCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: NativColors.blackBorder, width: 0.5)),
      child: Stack(
        children: [
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              title: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.order['customerName'] as String? ?? '—',
                      style: const TextStyle(color: NativColors.cream, fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 3),
                  Text('${widget.order['totalAmount'] ?? 0} جنيه',
                      style: const TextStyle(color: NativColors.goldLight, fontSize: 13)),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: color.withOpacity(0.3), width: 0.5)),
                    child: Text(_statusLabels[status] ?? status,
                        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold))),
              ]),
              children: [
                Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Items
                  const Text('المنتجات المطلوبة:', style: TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  ...(widget.order['items'] as List).map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('• ${item['name']} × ${item['qty']}', style: const TextStyle(color: NativColors.creamMuted, fontSize: 13)),
                        Text('${item['price'] * item['qty']} ج', style: const TextStyle(color: NativColors.cream, fontSize: 12)),
                      ]))),
                  
                  const Divider(height: 24, color: NativColors.blackBorder),

                  // Notify Customer Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('إبلاغ العميل بالتحديث:', style: TextStyle(color: NativColors.gold, fontSize: 10, fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () => _notifyCustomerViaWhatsApp(status),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF25D366).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF25D366).withOpacity(0.5), width: 0.5),
                          ),
                          child: const Row(
                            children: [
                              FaIcon(FontAwesomeIcons.whatsapp, color: Color(0xFF25D366), size: 14),
                              SizedBox(width: 6),
                              Text('إرسال عبر واتساب', style: TextStyle(color: Color(0xFF25D366), fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Update Status Buttons
                  const Text('تغيير حالة الطلب:', style: TextStyle(color: NativColors.creamDim, fontSize: 10)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8,
                      children: _statusLabels.entries.map((e) {
                        final isSelected = status == e.key;
                        final c = _statusColors[e.key] ?? NativColors.creamDim;
                        return GestureDetector(
                            onTap: isSelected || _updating ? null : () => _updateStatus(e.key),
                            child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                    color: isSelected ? c.withOpacity(0.2) : NativColors.blackSoft,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: isSelected ? c : NativColors.blackBorder, width: isSelected ? 1.5 : 0.5)),
                                child: Text(e.value, style: TextStyle(color: isSelected ? c : NativColors.creamDim, fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))));
                      }).toList()),
                ])),
              ],
            ),
          ),
          if (_updating)
             Positioned.fill(
              child: Container(
                decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.all(Radius.circular(12))),
                child: Center(child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 2)),
              ),
            ),
        ],
      ),
    );
  }
}
