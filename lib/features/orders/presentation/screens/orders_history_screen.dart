// lib/features/orders/presentation/screens/orders_history_screen.dart
// NATIV — Orders History للعميل (محلي في الـ device)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';


// Provider بيحفظ الطلبات محلياً في الـ session
final ordersHistoryProvider = StateProvider<List<Map<String, dynamic>>>((_) => []);

class OrdersHistoryScreen extends ConsumerWidget {
  const OrdersHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersHistoryProvider);

    return Scaffold(
      backgroundColor: NativColors.black,
      appBar: AppBar(
        backgroundColor: NativColors.black,
        title: const Text('طلباتي',
            style: TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 4, fontWeight: FontWeight.w300)),
      ),
      body: orders.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 72, height: 72,
            decoration: BoxDecoration(shape: BoxShape.circle,
                border: Border.all(color: NativColors.blackBorder, width: 0.5)),
            child: const Icon(Icons.receipt_long_outlined, size: 32, color: NativColors.creamDim)),
        const SizedBox(height: 16),
        const Text('لا توجد طلبات بعد', style: TextStyle(color: NativColors.creamMuted, fontSize: 15)),
        const SizedBox(height: 6),
        const Text('طلباتك ستظهر هنا بعد الشراء', style: TextStyle(color: NativColors.creamDim, fontSize: 12)),
      ]))
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final order = orders[i];
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: NativColors.blackCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: NativColors.blackBorder, width: 0.5)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('طلب #${order['id'] ?? '—'}',
                    style: const TextStyle(color: NativColors.cream, fontSize: 13, fontWeight: FontWeight.w500)),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: NativColors.gold.withOpacity(0.1), borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: NativColors.gold.withOpacity(0.3), width: 0.5)),
                    child: const Text('قيد الانتظار', style: TextStyle(color: NativColors.gold, fontSize: 11))),
              ]),
              const SizedBox(height: 10),
              if (order['items'] != null)
                ...(order['items'] as List).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• ${item['name']} × ${item['qty']}',
                        style: const TextStyle(color: NativColors.creamMuted, fontSize: 12)))),
              Container(margin: const EdgeInsets.symmetric(vertical: 10), height: 0.5, color: NativColors.blackBorder),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('الإجمالي', style: TextStyle(color: NativColors.creamDim, fontSize: 12)),
                Text('${order['totalAmount'] ?? 0} جنيه',
                    style: const TextStyle(color: NativColors.goldLight, fontSize: 14, fontWeight: FontWeight.w300)),
              ]),
            ]),
          );
        },
      ),
    );
  }
}