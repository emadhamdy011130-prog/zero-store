import 'package:flutter/material.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'checkout_screen.dart';
import 'product_details_screen.dart';
import 'shop_screen.dart';

class CartScreen extends StatefulWidget {
  final bool standalone;
  const CartScreen({super.key, this.standalone = false});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _coupon = TextEditingController();

  @override
  void dispose() {
    _coupon.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    final state = AppScope.of(context);
    final code = _coupon.text.trim();
    if (code.isEmpty) return;
    final ok = state.applyCoupon(code);
    FocusScope.of(context).unfocus();
    if (ok) {
      _coupon.clear();
      showSnack(context, '${L.t(context, 'couponApplied')}: ${state.couponCode}', icon: Icons.local_offer_rounded);
    } else {
      showSnack(context, L.t(context, 'couponInvalid'), icon: Icons.error_outline_rounded);
    }
    setState(() {});
  }

  void _openShop() {
    if (widget.standalone) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ShopScreen(showBack: true)));
    } else {
      AppScope.of(context).setTab(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (widget.standalone)
              AppTopBar(title: '${L.t(context, 'cart')} (${state.cartCount})')
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
                child: Row(
                  children: [
                    Text('${L.t(context, 'cart')} (${state.cartCount})', style: TextStyle(fontFamily: 'Cairo', fontSize: 23, fontWeight: FontWeight.w900, color: context.textColor)),
                    const Spacer(),
                    const ZeroWordmark(size: 24),
                  ],
                ),
              ),
            Expanded(
              child: state.cart.isEmpty
                  ? EmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: L.t(context, 'cartEmpty'),
                      subtitle: L.t(context, 'cartEmptySub'),
                      action: GradientButton(label: L.t(context, 'startShopping'), icon: Icons.storefront_rounded, onPressed: _openShop),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 130),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        ...state.cart.map((item) => _CartTile(item: item)),
                        const SizedBox(height: 12),
                        // Coupon
                        if (state.couponCode == null) ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _coupon,
                                  textCapitalization: TextCapitalization.characters,
                                  onSubmitted: (_) => _applyCoupon(),
                                  style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: context.textColor),
                                  decoration: InputDecoration(
                                    hintText: L.t(context, 'couponHint'),
                                    prefixIcon: const Icon(Icons.local_offer_outlined, size: 19, color: AppColors.violet),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                height: 52,
                                child: GradientButton(label: L.t(context, 'apply'), height: 52, radius: 18, onPressed: _applyCoupon),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(L.t(context, 'couponTry'), style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: context.subText)),
                        ] else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(color: AppColors.mint.withOpacity(0.14), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.mint.withOpacity(0.4))),
                            child: Row(
                              children: [
                                const Icon(Icons.local_offer_rounded, size: 18, color: AppColors.mintDeep),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${L.t(context, 'couponApplied')}: ${state.couponCode}${state.freeShipCoupon ? ' • ${L.t(context, 'freeShipping')}' : ' (-${(state.couponPercent * 100).round()}%)'}',
                                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.mintDeep),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    state.removeCoupon();
                                    showSnack(context, L.t(context, 'couponRemoved'));
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.close_rounded, size: 18, color: AppColors.mintDeep),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        GlassCard(
                          radius: 26,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              TotalsSummary(
                                subtotal: state.subtotal,
                                discount: state.discount,
                                shipping: state.shipping,
                                tax: state.tax,
                                total: state.total,
                                coupon: state.couponCode,
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: double.infinity,
                                child: GradientButton(
                                  label: '${L.t(context, 'checkout')} • ${money(context, state.total)}',
                                  icon: Icons.lock_outline_rounded,
                                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                                ),
                              ),
                            ],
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

class _CartTile extends StatelessWidget {
  final CartItem item;
  const _CartTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = productById(item.productId);
    if (p == null) return const SizedBox.shrink();
    final lang = state.lang;
    final colorName = p.colors.isNotEmpty && item.colorIndex < p.colors.length ? p.colors[item.colorIndex.clamp(0, p.colors.length - 1)].name(lang) : '';
    final variant = [if (colorName.isNotEmpty) colorName, if (item.size.isNotEmpty) item.size, if (item.version.isNotEmpty) item.version].join(' • ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: const Color(0xFF2B1B75).withOpacity(context.isDark ? 0.22 : 0.05), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailsScreen(productId: p.id))),
              child: Container(
                width: 84,
                height: 84,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(gradient: productImageGradient(p.category), borderRadius: BorderRadius.circular(20)),
                child: Image.asset(p.image, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(p.name(lang), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w800, color: context.textColor, height: 1.4)),
                      ),
                      InkWell(
                        onTap: () {
                          state.removeFromCart(item);
                          showSnack(context, L.t(context, 'removedFromCart'), icon: Icons.delete_outline_rounded);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                  if (variant.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(variant, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: context.subText, fontWeight: FontWeight.w600)),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: PriceRow(price: p.price * item.qty, priceSize: 14.5)),
                      QuantityStepper(qty: item.qty, onChanged: (v) => state.updateCartQty(item, v)),
                    ],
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
