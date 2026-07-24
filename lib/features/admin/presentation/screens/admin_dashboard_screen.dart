// lib/features/admin/presentation/screens/admin_dashboard_screen.dart
// NATIV — Luxury Admin Dashboard
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/router/app_router_final.dart';
import '../../../../core/theme/app_theme.dart';


class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync   = ref.watch(orderStatsProvider);
    final ordersAsync  = ref.watch(ordersApiProvider);
    final auth         = ref.watch(firebaseAuthProvider);
    final selectedPeriod = ref.watch(statsPeriodProvider);

    return Scaffold(
      backgroundColor: NativColors.black,
      body: RefreshIndicator(
        color: NativColors.gold,
        backgroundColor: NativColors.blackCard,
        onRefresh: () async {
          ref.invalidate(orderStatsProvider);
          ref.invalidate(ordersApiProvider);
        },
        child: CustomScrollView(slivers: [

          // ── App Bar ───────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: NativColors.black,
            title: const Text('NATIV ADMIN',
                style: TextStyle(color: NativColors.gold, fontSize: 14, letterSpacing: 6, fontWeight: FontWeight.w300)),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: NativColors.creamDim, size: 20),
                onPressed: () async {
                  await auth.signOut();
                  if (context.mounted) context.go(RouteNames.adminLogin);
                },
              ),
              const SizedBox(width: 4),
            ],
          ),

          // ── Welcome ───────────────────────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('أهلاً بك،', style: TextStyle(color: NativColors.creamDim, fontSize: 13)),
              const SizedBox(height: 4),
              Text(auth.currentUser?.email?.split('@').first ?? 'Admin',
                  style: const TextStyle(color: NativColors.cream, fontSize: 20, fontWeight: FontWeight.w300, letterSpacing: 1)),
              Container(margin: const EdgeInsets.only(top: 16, bottom: 24), height: 0.5, color: NativColors.blackBorder),
            ]),
          )),

          // ── Period Selector (New) ─────────────────────────
          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('إحصائيات الإيرادات', style: TextStyle(color: NativColors.cream, fontSize: 13)),
                Row(
                  children: [
                    _PeriodChip(label: 'اليوم', value: 'daily', selected: selectedPeriod == 'daily'),
                    const SizedBox(width: 6),
                    _PeriodChip(label: 'الأسبوع', value: 'weekly', selected: selectedPeriod == 'weekly'),
                    const SizedBox(width: 6),
                    _PeriodChip(label: 'الشهر', value: 'monthly', selected: selectedPeriod == 'monthly'),
                    const SizedBox(width: 6),
                    _PeriodChip(label: 'السنة', value: 'yearly', selected: selectedPeriod == 'yearly'),
                  ],
                ),
              ],
            ),
          )),

          // ── Stats Cards ───────────────────────────────────
          SliverToBoxAdapter(child: statsAsync.when(
            loading: () => const Center(child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1))),
            error: (e, _) => Padding(
                padding: const EdgeInsets.all(20),
                child: _ErrorCard(message: e.toString())),
            data: (stats) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [
                // Big revenue card
                _BigStatCard(
                  label: 'إجمالي الإيرادات (${_getPeriodLabel(selectedPeriod)})',
                  value: '${stats['totalRevenue'] ?? 0}',
                  unit: 'جنيه',
                ),
                const SizedBox(height: 12),
                // Small stats row
                Row(children: [
                  _SmallStatCard(label: 'الطلبات', value: '${stats['total'] ?? 0}', icon: Icons.receipt_long_outlined, color: NativColors.gold),
                  const SizedBox(width: 12),
                  _SmallStatCard(label: 'انتظار', value: '${stats['pending'] ?? 0}', icon: Icons.hourglass_top_outlined, color: const Color(0xFFE09A4C)),
                  const SizedBox(width: 12),
                  _SmallStatCard(label: 'تسليم', value: '${stats['delivered'] ?? 0}', icon: Icons.check_circle_outline, color: NativColors.success),
                ]),
              ]),
            ),
          )),

          // ── Actions ───────────────────────────────────────
          const SliverToBoxAdapter(child: Padding(
            padding: EdgeInsets.fromLTRB(20, 28, 20, 12),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('إجراءات سريعة', style: TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 1)),
              Text('ACTIONS', style: TextStyle(color: NativColors.gold, fontSize: 9, letterSpacing: 3)),
            ]),
          )),

          SliverToBoxAdapter(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [
              _ActionCard(
                icon: Icons.receipt_long_outlined,
                title: 'الطلبات الواردة',
                subtitle: 'عرض وإدارة طلبات العملاء',
                onTap: () => context.push(RouteNames.adminOrders),
              ),
              const SizedBox(height: 10),
              _ActionCard(
                icon: Icons.inventory_2_outlined,
                title: 'إدارة المنتجات',
                subtitle: 'إضافة وتعديل وحذف المنتجات',
                onTap: () => context.push(RouteNames.adminProducts),
              ),
              const SizedBox(height: 10),
              _ActionCard(
                icon: Icons.add_circle_outline,
                title: 'إضافة منتج جديد',
                subtitle: 'أضف منتجاً جديداً للمتجر',
                onTap: () => context.push(RouteNames.adminAddProduct),
                isGold: true,
              ),
            ]),
          )),

          // ── Latest Orders ─────────────────────────────────
          const SliverToBoxAdapter(child: Padding(
            padding: EdgeInsets.fromLTRB(20, 28, 20, 12),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('آخر الطلبات', style: TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 1)),
              Text('RECENT', style: TextStyle(color: NativColors.gold, fontSize: 9, letterSpacing: 3)),
            ]),
          )),

          SliverToBoxAdapter(child: ordersAsync.when(
            loading: () => const Center(child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1))),
            error: (e, _) => const SizedBox.shrink(),
            data: (orders) {
              if (orders.isEmpty) return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('لا توجد طلبات بعد', style: TextStyle(color: NativColors.creamDim)));
              return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: Column(children: orders.take(5).map((o) => _OrderRow(order: o)).toList()));
            },
          )),
        ]),
      ),
    );
  }

  String _getPeriodLabel(String period) {
    switch (period) {
      case 'daily': return 'اليوم';
      case 'weekly': return 'الأسبوع';
      case 'yearly': return 'السنة';
      default: return 'الشهر';
    }
  }
}

// ── Period Chip Widget ───────────────────────────────────────
class _PeriodChip extends ConsumerWidget {
  final String label, value;
  final bool selected;
  const _PeriodChip({required this.label, required this.value, required this.selected});

  @override
  Widget build(BuildContext context, WidgetRef ref) => GestureDetector(
    onTap: () => ref.read(statsPeriodProvider.notifier).state = value,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: selected ? NativColors.gold : NativColors.blackCard,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: selected ? NativColors.gold : NativColors.blackBorder, width: 0.5),
      ),
      child: Text(label, style: TextStyle(color: selected ? NativColors.black : NativColors.creamDim, fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
    ),
  );
}

// ── Big Stat Card ────────────────────────────────────────────
class _BigStatCard extends StatelessWidget {
  final String label, value, unit;
  const _BigStatCard({required this.label, required this.value, required this.unit});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: NativColors.blackCard,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: NativColors.gold.withOpacity(0.3), width: 0.5),
    ),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: NativColors.creamDim, fontSize: 11, letterSpacing: 2)),
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(value, style: const TextStyle(color: NativColors.gold, fontSize: 32, fontWeight: FontWeight.w300)),
          Padding(padding: const EdgeInsets.only(bottom: 4, right: 6),
              child: Text(unit, style: const TextStyle(color: NativColors.goldLight, fontSize: 14))),
        ]),
      ]),
      Container(width: 48, height: 48,
          decoration: BoxDecoration(color: NativColors.goldGlow, shape: BoxShape.circle),
          child: const Icon(Icons.trending_up, color: NativColors.gold, size: 22)),
    ]),
  );
}

// ── Small Stat Card ───────────────────────────────────────────
class _SmallStatCard extends StatelessWidget {
  final String label, value; final IconData icon; final Color color;
  const _SmallStatCard({required this.label, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: NativColors.blackCard,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: NativColors.blackBorder, width: 0.5),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(height: 8),
      Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w300)),
      Text(label, style: const TextStyle(color: NativColors.creamDim, fontSize: 11)),
    ]),
  ));
}

// ── Action Card ───────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  final IconData icon; final String title, subtitle;
  final VoidCallback onTap; final bool isGold;
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap, this.isGold = false});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isGold ? NativColors.goldGlow : NativColors.blackCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isGold ? NativColors.gold.withOpacity(0.4) : NativColors.blackBorder, width: 0.5),
      ),
      child: Row(children: [
        Container(width: 40, height: 40,
            decoration: BoxDecoration(color: isGold ? NativColors.gold.withOpacity(0.2) : NativColors.blackSoft, shape: BoxShape.circle),
            child: Icon(icon, color: isGold ? NativColors.gold : NativColors.creamMuted, size: 18)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: isGold ? NativColors.gold : NativColors.cream, fontSize: 14, fontWeight: FontWeight.w500)),
          Text(subtitle, style: const TextStyle(color: NativColors.creamDim, fontSize: 12)),
        ])),
        Icon(Icons.arrow_forward_ios, size: 12, color: isGold ? NativColors.gold : NativColors.creamDim),
      ]),
    ),
  );
}

// ── Order Row ────────────────────────────────────────────────
class _OrderRow extends StatelessWidget {
  final Map<String, dynamic> order;
  const _OrderRow({required this.order});

  static const _statusColors = {'pending': Color(0xFFE09A4C), 'confirmed': Color(0xFF4C7CE0), 'shipped': Color(0xFF9B4CE0), 'delivered': NativColors.success, 'cancelled': NativColors.error};
  static const _statusLabels = {'pending': 'انتظار', 'confirmed': 'مؤكد', 'shipped': 'شُحن', 'delivered': 'تم التسليم', 'cancelled': 'ملغي'};

  @override
  Widget build(BuildContext context) {
    final status = order['status'] as String? ?? 'pending';
    final color  = _statusColors[status] ?? NativColors.creamDim;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NativColors.blackCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: NativColors.blackBorder, width: 0.5),
      ),
      child: Row(children: [
        Container(width: 36, height: 36,
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.receipt_outlined, color: color, size: 16)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(order['customerName'] as String? ?? '—',
              style: const TextStyle(color: NativColors.cream, fontSize: 13, fontWeight: FontWeight.w500)),
          Text('${order['totalAmount'] ?? 0} جنيه',
              style: const TextStyle(color: NativColors.creamDim, fontSize: 12)),
        ])),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(_statusLabels[status] ?? status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500))),
      ]),
    );
  }
}

// ── Error Card ───────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: NativColors.error.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: NativColors.error.withOpacity(0.2))),
      child: Text('خطأ: $message', style: const TextStyle(color: NativColors.error, fontSize: 13)));
}
