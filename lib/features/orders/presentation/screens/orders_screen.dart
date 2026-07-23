// lib/features/orders/presentation/screens/orders_screen.dart
// NATIV — Luxury Orders Screen (Admin)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        title: const Text('الطلبات', style: TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 4, fontWeight: FontWeight.w300)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: NativColors.creamDim, size: 20),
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
          if (orders.isEmpty) return const Center(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.inbox_outlined, size: 56, color: NativColors.creamDim),
                SizedBox(height: 12),
                Text('لا توجد طلبات بعد', style: TextStyle(color: NativColors.creamMuted, fontSize: 15)),
              ]));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _OrderCard(order: orders[i], ref: ref),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final WidgetRef ref;
  const _OrderCard({required this.order, required this.ref});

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

  @override
  Widget build(BuildContext context) {
    final status = order['status'] as String? ?? 'pending';
    final color  = _statusColors[status] ?? NativColors.creamDim;

    return Container(
      decoration: BoxDecoration(
          color: NativColors.blackCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: NativColors.blackBorder, width: 0.5)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          title: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(order['customerName'] as String? ?? '—',
                  style: const TextStyle(color: NativColors.cream, fontSize: 14, fontWeight: FontWeight.w400)),
              const SizedBox(height: 3),
              Text('${order['totalAmount'] ?? 0} جنيه',
                  style: const TextStyle(color: NativColors.goldLight, fontSize: 13, fontWeight: FontWeight.w300)),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color.withOpacity(0.3), width: 0.5)),
                child: Text(_statusLabels[status] ?? status,
                    style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500))),
          ]),
          children: [
            Container(margin: const EdgeInsets.symmetric(horizontal: 16), height: 0.5, color: NativColors.blackBorder),
            Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Items
              if (order['items'] != null) ...[
                const Text('المنتجات', style: TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 2)),
                const SizedBox(height: 8),
                ...(order['items'] as List).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('• ${item['name']} × ${item['qty']}', style: const TextStyle(color: NativColors.creamMuted, fontSize: 13)),
                      Text('${item['price'] * item['qty']} ج', style: const TextStyle(color: NativColors.cream, fontSize: 13)),
                    ]))),
                Container(margin: const EdgeInsets.symmetric(vertical: 12), height: 0.5, color: NativColors.blackBorder),
              ],
              // Notes
              if ((order['notes'] as String? ?? '').isNotEmpty) ...[
                const Text('ملاحظات', style: TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 2)),
                const SizedBox(height: 6),
                Text(order['notes'] as String, style: const TextStyle(color: NativColors.creamMuted, fontSize: 13)),
                Container(margin: const EdgeInsets.symmetric(vertical: 12), height: 0.5, color: NativColors.blackBorder),
              ],
              // Status Update
              const Text('تغيير الحالة', style: TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 2)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8,
                  children: _statusLabels.entries.map((e) {
                    final isSelected = status == e.key;
                    final c = _statusColors[e.key] ?? NativColors.creamDim;
                    return GestureDetector(
                        onTap: () => ref.read(updateOrderStatusProvider).call(order['id'] as String, e.key),
                        child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                                color: isSelected ? c.withOpacity(0.15) : NativColors.blackSoft,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: isSelected ? c : NativColors.blackBorder, width: isSelected ? 1 : 0.5)),
                            child: Text(e.value, style: TextStyle(color: isSelected ? c : NativColors.creamDim, fontSize: 12, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal))));
                  }).toList()),
            ])),
          ],
        ),
      ),
    );
  }
}