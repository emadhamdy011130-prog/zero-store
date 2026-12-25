import 'dart:async';
import 'package:flutter/material.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'orders_screen.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final order = state.orderById(widget.orderId);
    if (order == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppTopBar(title: L.t(context, 'orderDetails')),
              Expanded(child: EmptyState(icon: Icons.receipt_long_outlined, title: L.t(context, 'noOrders'), subtitle: L.t(context, 'noOrdersSub'))),
            ],
          ),
        ),
      );
    }
    final lang = state.lang;
    final now = DateTime.now();
    final status = order.statusIndexAt(now);
    final icons = [Icons.verified_rounded, Icons.inventory_2_rounded, Icons.local_shipping_rounded, Icons.home_rounded];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(title: L.t(context, 'orderDetails')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 40),
                physics: const BouncingScrollPhysics(),
                children: [
                  // Header card
                  Container(
                    clipBehavior: Clip.antiAlias,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(gradient: AppColors.gradVioletDeep, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: AppColors.violet.withOpacity(0.32), blurRadius: 26, offset: const Offset(0, 12))]),
                    child: Stack(
                      children: [
                        Positioned(top: -50, right: -30, child: Container(width: 140, height: 140, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle))),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const ZeroMark(size: 34, onGradient: true),
                                const SizedBox(width: 8),
                                const Text('ZerO Store', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
                                  child: Text(L.t(context, 'status$status'), style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text('${L.t(context, 'orderNumber')}: #${order.id}', style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text('${L.t(context, 'orderDate')}: ${formatOrderDate(order.createdAt)}', style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.82), fontSize: 11.5, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 16),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(money(context, order.total), style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1)),
                                const Spacer(),
                                Text('${order.items.fold<int>(0, (s, i) => s + i.qty)} ${L.t(context, 'items')}', style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.85), fontSize: 12, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionHeader(title: L.t(context, 'tracking')),
                  const SizedBox(height: 10),
                  GlassCard(
                    radius: 26,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ...List.generate(4, (i) {
                          final done = i <= status;
                          final active = i == status;
                          final stepColor = done ? (i == 3 ? AppColors.mintDeep : AppColors.violet) : context.subText.withOpacity(0.4);
                          final stepTime = order.createdAt.add(Duration(seconds: i * 75));
                          return IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        gradient: done ? (i == 3 ? AppColors.gradMint : AppColors.gradViolet) : null,
                                        color: done ? null : context.softViolet,
                                        shape: BoxShape.circle,
                                        boxShadow: active ? [BoxShadow(color: stepColor.withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 6))] : null,
                                      ),
                                      child: Icon(icons[i], color: done ? Colors.white : context.subText.withOpacity(0.55), size: 21),
                                    ),
                                    if (i < 3)
                                      Expanded(
                                        child: Container(
                                          width: 3,
                                          margin: const EdgeInsets.symmetric(vertical: 4),
                                          decoration: BoxDecoration(
                                            gradient: i < status ? AppColors.gradViolet : null,
                                            color: i < status ? null : context.line,
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 4, bottom: 18),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                L.t(context, 'status$i'),
                                                style: TextStyle(fontFamily: 'Cairo', fontSize: 14.5, fontWeight: done ? FontWeight.w800 : FontWeight.w600, color: done ? context.textColor : context.subText),
                                              ),
                                            ),
                                            if (done)
                                              Text(
                                                '${stepTime.hour.toString().padLeft(2, '0')}:${stepTime.minute.toString().padLeft(2, '0')}',
                                                style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: context.subText, fontWeight: FontWeight.w600),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(L.t(context, 'statusSub$i'), style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: context.subText, height: 1.6)),
                                        if (active && status < 3) ...[
                                          const SizedBox(height: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                            decoration: BoxDecoration(color: AppColors.violet.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 1.8, color: AppColors.violet.withOpacity(0.8))),
                                                const SizedBox(width: 6),
                                                Text('${L.t(context, 'status$status')}...', style: const TextStyle(fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.violet)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(title: L.t(context, 'items')),
                  const SizedBox(height: 10),
                  GlassCard(
                    radius: 26,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: order.items.map((item) {
                        final p = productById(item.productId);
                        if (p == null) return const SizedBox.shrink();
                        final colorName = p.colors.isNotEmpty && item.colorIndex < p.colors.length ? p.colors[item.colorIndex.clamp(0, p.colors.length - 1)].name(lang) : '';
                        final variant = [if (colorName.isNotEmpty) colorName, if (item.size.isNotEmpty) item.size, if (item.version.isNotEmpty) item.version].join(' • ');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(gradient: productImageGradient(p.category), borderRadius: BorderRadius.circular(16)),
                                child: Image.asset(p.image, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.name(lang), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: context.textColor)),
                                    if (variant.isNotEmpty)
                                      Text(variant, style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: context.subText, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 2),
                                    Text('${L.t(context, 'quantity')}: ${item.qty}', style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: context.subText)),
                                  ],
                                ),
                              ),
                              Text(money(context, p.price * item.qty), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: context.textColor)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(title: L.t(context, 'deliveryAddress')),
                  const SizedBox(height: 10),
                  GlassCard(
                    radius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(color: context.softViolet, borderRadius: BorderRadius.circular(13)),
                              child: const Icon(Icons.location_on_rounded, color: AppColors.violet, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(order.addressName, style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 13, color: context.textColor)),
                                  Text(order.addressPhone, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: context.subText)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(color: context.softViolet, borderRadius: BorderRadius.circular(10)),
                              child: Text(L.t(context, order.paymentMethod == 'card' ? 'card' : 'cod'), style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.violet)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('${order.addressCity} — ${order.addressDetails}', style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: context.subText, height: 1.7)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(title: L.t(context, 'orderSummary')),
                  const SizedBox(height: 10),
                  GlassCard(
                    radius: 24,
                    padding: const EdgeInsets.all(16),
                    child: TotalsSummary(
                      subtotal: order.subtotal,
                      discount: order.discount,
                      shipping: order.shipping,
                      tax: order.tax,
                      total: order.total,
                      coupon: order.coupon,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
