import 'package:flutter/material.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String productId;
  const ProductDetailsScreen({super.key, required this.productId});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _color = 0;
  String _size = '';
  String _version = '';
  int _qty = 1;
  int _gallery = 0;
  final PageController _galleryController = PageController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = productById(widget.productId);
    if (p != null) {
      if (_size.isEmpty && p.sizes.isNotEmpty) _size = p.sizes.length > 1 ? p.sizes[1] : p.sizes.first;
      if (_version.isEmpty && p.versions.isNotEmpty) _version = p.versions.first;
    }
  }

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  String _galleryImage(Product p, int i) {
    if (i == 0) return p.image;
    final base = p.image.replaceAll('.jpg', '');
    return '${base}_${i == 1 ? 'b' : 'c'}.jpg';
  }

  void _addToCart(Product p) {
    final state = AppScope.of(context);
    state.addToCart(productId: p.id, colorIndex: _color, size: _size, version: _version, qty: _qty);
    showSnack(context, L.t(context, 'addedToCart'), icon: Icons.check_circle_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final p = productById(widget.productId);
    if (p == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('ZerO')),
        body: Center(child: Text(L.t(context, 'noProducts'))),
      );
    }
    final state = AppScope.of(context);
    final lang = state.lang;
    final fav = state.isFavorite(p.id);
    final similar = kProducts.where((e) => e.id != p.id && e.category == p.category).toList()
      ..addAll(kProducts.where((e) => e.id != p.id && e.category != p.category).take(3))
      ..toList();
    final gradient = (p.category == 'shoes' || p.category == 'watches') ? AppColors.gradMint : AppColors.gradViolet;
    final selectedColor = p.colors.isNotEmpty ? p.colors[_color.clamp(0, p.colors.length - 1)] : null;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 360,
            backgroundColor: context.bg,
            elevation: 0,
            leadingWidth: 64,
            leading: Padding(
              padding: const EdgeInsetsDirectional.only(start: 14),
              child: Center(child: CircleIconButton(icon: Icons.arrow_back_ios_new_rounded, size: 44, onTap: () => Navigator.of(context).maybePop())),
            ),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 14),
                child: Center(
                  child: CircleIconButton(
                    icon: fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    iconColor: fav ? AppColors.danger : context.textColor,
                    size: 44,
                    onTap: () {
                      state.toggleFavorite(p.id);
                      showSnack(context, L.t(context, state.isFavorite(p.id) ? 'addedToFavorites' : 'removedFromFavorites'), icon: Icons.favorite_rounded);
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(34)),
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: productImageGradient(p.category)),
                      child: PageView.builder(
                        controller: _galleryController,
                        itemCount: 3,
                        onPageChanged: (i) => setState(() => _gallery = i),
                        itemBuilder: (_, i) => Image.asset(
                          _galleryImage(p, i),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.asset(p.image, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        3,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.symmetric(horizontal: 3.5),
                          width: _gallery == i ? 22 : 7,
                          height: 7,
                          decoration: BoxDecoration(color: _gallery == i ? AppColors.violet : Colors.white.withOpacity(0.85), borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4)]),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: context.softViolet, borderRadius: BorderRadius.circular(12)),
                        child: Text(categoryName(p.category, lang), style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.violet)),
                      ),
                      const SizedBox(width: 8),
                      Text(p.brand, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w600, color: context.subText)),
                      const Spacer(),
                      if ((p.oldPrice ?? 0) > p.price)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(gradient: AppColors.gradMint, borderRadius: BorderRadius.circular(12)),
                          child: Text('-${p.discountPercent}%', style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF063B2C))),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(p.name(lang), style: TextStyle(fontFamily: 'Cairo', fontSize: 23, fontWeight: FontWeight.w900, color: context.textColor, height: 1.4)),
                  const SizedBox(height: 10),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      RatingStars(rating: p.rating, size: 16, count: p.reviewsCount),
                      Container(width: 1, height: 14, color: context.line),
                      Text('${p.sold}+ ${L.t(context, 'sold')}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: context.subText, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(money(context, p.price), style: const TextStyle(fontFamily: 'Cairo', fontSize: 27, fontWeight: FontWeight.w900, color: AppColors.violet, height: 1)),
                      const SizedBox(width: 10),
                      if ((p.oldPrice ?? 0) > p.price)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            money(context, p.oldPrice!),
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w600, color: context.subText, decoration: TextDecoration.lineThrough),
                          ),
                        ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: AppColors.mint.withOpacity(0.16), borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.mintDeep),
                            const SizedBox(width: 4),
                            Text(L.t(context, 'inStock'), style: const TextStyle(fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.mintDeep)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (p.colors.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _label(L.t(context, 'color'), selectedColor?.name(lang) ?? ''),
                    const SizedBox(height: 10),
                    Row(
                      children: List.generate(p.colors.length, (i) {
                        final c = p.colors[i];
                        final active = i == _color;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 12),
                          child: GestureDetector(
                            onTap: () => setState(() => _color = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 42,
                              height: 42,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: active ? AppColors.violet : Colors.transparent, width: 2),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Color(c.value),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: context.line, width: 1.5),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 2))],
                                ),
                                child: active ? Icon(Icons.check_rounded, size: 18, color: c.value > 0xFFAAAAAA ? const Color(0xFF1F1B3A) : Colors.white) : null,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                  if (p.sizes.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _label(L.t(context, 'size'), _size),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: p.sizes.map((s) {
                        final active = _size == s;
                        return GestureDetector(
                          onTap: () => setState(() => _size = s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            constraints: const BoxConstraints(minWidth: 48),
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: active ? gradient : null,
                              color: active ? null : context.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: active ? Colors.transparent : context.line),
                            ),
                            child: Text(
                              s,
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800, color: active ? Colors.white : context.textColor),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  if (p.versions.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _label(L.t(context, 'version'), _version),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: p.versions.map((v) {
                        final active = _version == v;
                        return GestureDetector(
                          onTap: () => setState(() => _version = v),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active ? AppColors.violet.withOpacity(0.12) : context.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: active ? AppColors.violet : context.line, width: active ? 1.5 : 1),
                            ),
                            child: Text(v, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: active ? AppColors.violet : context.textColor)),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(child: _label(L.t(context, 'quantity'), '')),
                      QuantityStepper(qty: _qty, onChanged: (v) => setState(() => _qty = v)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GlassCard(
                    radius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(width: 4, height: 18, decoration: BoxDecoration(gradient: AppColors.gradViolet, borderRadius: BorderRadius.circular(4))),
                            const SizedBox(width: 8),
                            Text(L.t(context, 'description'), style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: context.textColor)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(p.desc(lang), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, height: 1.9, color: context.subText)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _tag(Icons.local_shipping_outlined, L.t(context, 'freeShipping')),
                            _tag(Icons.verified_outlined, L.t(context, 'inStock')),
                            _tag(Icons.branding_watermark_outlined, p.brand),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionHeader(title: '${L.t(context, 'reviews')} (${p.reviewsCount})'),
                  const SizedBox(height: 8),
                  ...p.reviews.take(2).map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          radius: 20,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(gradient: AppColors.gradViolet, shape: BoxShape.circle),
                                    child: Text(r.name.characters.first, style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(r.name, style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 13, color: context.textColor)),
                                        RatingStars(rating: r.rating, size: 12),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(r.text(lang), style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, height: 1.8, color: context.subText)),
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 14),
                  SectionHeader(title: L.t(context, 'similarProducts')),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 272,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: similar.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (_, i) => ProductCard(product: similar[i], width: 174),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [BoxShadow(color: const Color(0xFF2B1B75).withOpacity(context.isDark ? 0.4 : 0.12), blurRadius: 24, offset: const Offset(0, -6))],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    state.toggleFavorite(p.id);
                    showSnack(context, L.t(context, state.isFavorite(p.id) ? 'addedToFavorites' : 'removedFromFavorites'), icon: Icons.favorite_rounded);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: fav ? AppColors.danger.withOpacity(0.12) : context.softViolet,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: fav ? AppColors.danger.withOpacity(0.4) : Colors.transparent),
                    ),
                    child: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: fav ? AppColors.danger : AppColors.violet, size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GradientButton(
                    label: '${L.t(context, 'addToCart')} • ${money(context, p.price * _qty)}',
                    icon: Icons.shopping_bag_outlined,
                    gradient: gradient,
                    height: 54,
                    onPressed: () => _addToCart(p),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String title, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: context.textColor)),
        if (value.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text('• $value', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: context.subText)),
        ],
      ],
    );
  }

  Widget _tag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: context.softViolet, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.violet),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.violet)),
        ],
      ),
    );
  }
}
