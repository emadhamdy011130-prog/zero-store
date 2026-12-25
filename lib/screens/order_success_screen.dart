import 'package:flutter/material.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'order_details_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  const OrderSuccessScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final order = state.orderById(orderId);
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(top: -80, right: -70, child: Container(width: 240, height: 240, decoration: BoxDecoration(color: AppColors.violet.withOpacity(0.14), shape: BoxShape.circle))),
            Positioned(bottom: 100, left: -80, child: Container(width: 220, height: 220, decoration: BoxDecoration(color: AppColors.mint.withOpacity(0.14), shape: BoxShape.circle))),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: Column(
                  children: [
                    const Spacer(),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.6, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (_, v, child) => Transform.scale(scale: v, child: child),
                      child: Container(
                        width: 128,
                        height: 128,
                        decoration: BoxDecoration(
                          gradient: AppColors.gradMint,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: AppColors.mintDeep.withOpacity(0.35), blurRadius: 34, offset: const Offset(0, 16))],
                        ),
                        child: const Icon(Icons.check_rounded, color: Colors.white, size: 66),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Text(L.t(context, 'orderSuccess'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 26, fontWeight: FontWeight.w900, color: context.textColor)),
                    const SizedBox(height: 8),
                    Text(L.t(context, 'orderSuccessSub'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.subText, height: 1.8)),
                    const SizedBox(height: 24),
                    GlassCard(
                      radius: 26,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          _row(context, L.t(context, 'orderNumber'), orderId, mono: true),
                          Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Divider(color: context.line, height: 1)),
                          _row(context, L.t(context, 'paidVia'), L.t(context, order?.paymentMethod == 'card' ? 'card' : 'cod')),
                          if (order != null) ...[
                            Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Divider(color: context.line, height: 1)),
                            _row(context, L.t(context, 'total'), money(context, order.total), highlight: true),
                          ],
                        ],
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: GradientButton(
                        label: L.t(context, 'trackOrder'),
                        icon: Icons.local_shipping_outlined,
                        onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: orderId))),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SoftButton(
                        label: L.t(context, 'continueShopping'),
                        icon: Icons.storefront_outlined,
                        onPressed: () {
                          Navigator.of(context).popUntil((r) => r.isFirst);
                          state.setTab(0);
                        },
                      ),
                    ),
                  ],
                ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value, {bool mono = false, bool highlight = false}) {
    return Row(
      children: [
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: context.subText, fontWeight: FontWeight.w600)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontFamily: mono ? 'monospace' : 'Cairo',
            fontSize: highlight ? 18 : 13.5,
            fontWeight: FontWeight.w900,
            color: highlight ? AppColors.violet : context.textColor,
          ),
        ),
      ],
    );
  }
}
