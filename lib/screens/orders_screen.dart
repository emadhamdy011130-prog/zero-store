import 'package:flutter/material.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'order_details_screen.dart';
import 'shop_screen.dart';

String formatOrderDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} • ${two(d.hour)}:${two(d.minute)}';
}

Color statusColor(int index) {
  switch (index) {
    case 0:
      return AppColors.violet;
    case 1:
      return AppColors.amber;
    case 2:
      return AppColors.blue;
    default:
      return AppColors.mintDeep;
  }
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Row(
                children: [
                  Text(L.t(context, 'orders'), style: TextStyle(fontFamily: 'Cairo', fontSize: 23, fontWeight: FontWeight.w900, color: context.textColor)),
                  const Spacer(),
                  const ZeroWordmark(size: 24),
                ],
              ),
            ),
            Expanded(
              child: state.orders.isEmpty
                  ? EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: L.t(context, 'noOrders'),
                      subtitle: L.t(context, 'noOrdersSub'),
                      action: GradientButton(
                        label: L.t(context, 'startShopping'),
                        icon: Icons.storefront_rounded,
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(showBack: true))),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 130),
                      physics: const BouncingScrollPhysics(),
                      itemCount: state.orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (_, i) => _OrderCard(order: state.orders[i], now: now),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final DateTime now;
  const _OrderCard({required this.order, required this.now});

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang;
    final status = order.statusIndexAt(now);
    final color = statusColor(status);
    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: order.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(gradient: AppColors.gradViolet, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('#${order.id}', style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w900, color: context.textColor)),
                    Text(formatOrderDate(order.createdAt), style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: context.subText)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: color.withOpacity(0.14), borderRadius: BorderRadius.circular(12)),
                child: Text(L.t(context, 'status$status'), style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w800, color: color)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              ...order.items.take(3).map((item) {
                final p = productById(item.productId);
                if (p == null) return const SizedBox.shrink();
                return Container(
                  width: 46,
                  height: 46,
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(gradient: productImageGradient(p.category), borderRadius: BorderRadius.circular(14)),
                  child: Image.asset(p.image, fit: BoxFit.cover),
                );
              }),
              if (order.items.length > 3)
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: context.softViolet, borderRadius: BorderRadius.circular(14)),
                  child: Text('+${order.items.length - 3}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.violet)),
                ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${order.items.fold<int>(0, (s, i) => s + i.qty)} ${L.t(context, 'items')}', style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: context.subText)),
                  Text(money(context, order.total), style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.violet)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (status + 1) / 4,
              minHeight: 6,
              backgroundColor: context.softViolet,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  order.items.map((i) => productById(i.productId)?.name(lang) ?? '').where((n) => n.isNotEmpty).take(1).join(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: context.subText, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(L.t(context, 'trackOrder'), style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.violet)),
                  const SizedBox(width: 2),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.violet),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
