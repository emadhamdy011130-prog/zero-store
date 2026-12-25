import 'package:flutter/material.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../screens/product_details_screen.dart';
import '../theme.dart';
import 'common.dart';

LinearGradient productImageGradient(String category) {
  switch (category) {
    case 'earbuds':
      return const LinearGradient(colors: [Color(0xFFF0EBFF), Color(0xFFE2DAFF)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    case 'watches':
      return const LinearGradient(colors: [Color(0xFFE9F9F2), Color(0xFFD6F4E7)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    case 'shoes':
      return const LinearGradient(colors: [Color(0xFFE7F8F1), Color(0xFFD2F4E5)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    case 'accessories':
      return const LinearGradient(colors: [Color(0xFFFFF4E8), Color(0xFFFFE6D1)], begin: Alignment.topLeft, end: Alignment.bottomRight);
    default:
      return const LinearGradient(colors: [Color(0xFFEBF2FF), Color(0xFFDCE8FF)], begin: Alignment.topLeft, end: Alignment.bottomRight);
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final double? width;
  final bool horizontal;
  const ProductCard({super.key, required this.product, this.width, this.horizontal = false});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final fav = state.isFavorite(product.id);

    final image = Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: productImageGradient(product.category)),
              child: Image.asset(
                product.image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image_outlined, size: 42, color: AppColors.violetLight)),
              ),
            ),
          ),
        ),
        if (product.discountPercent > 0)
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(gradient: AppColors.gradMint, borderRadius: BorderRadius.circular(12)),
              child: Text(
                '-${product.discountPercent}%',
                style: const TextStyle(color: Color(0xFF063B2C), fontWeight: FontWeight.w900, fontSize: 11, fontFamily: 'Cairo'),
              ),
            ),
          ),
        Positioned(
          top: 6,
          right: 6,
          child: Material(
            color: Colors.white.withOpacity(0.85),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                state.toggleFavorite(product.id);
                showSnack(
                  context,
                  L.t(context, state.isFavorite(product.id) ? 'addedToFavorites' : 'removedFromFavorites'),
                  icon: state.isFavorite(product.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                );
              },
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 19,
                  color: fav ? AppColors.danger : const Color(0xFF5B5776),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: product.category == 'shoes' || product.category == 'watches' ? AppColors.gradMint : AppColors.gradViolet,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  state.addToCart(
                    productId: product.id,
                    size: product.sizes.isNotEmpty ? product.sizes.first : '',
                    version: product.versions.isNotEmpty ? product.versions.first : '',
                  );
                  showSnack(context, L.t(context, 'addedToCart'), icon: Icons.check_circle_rounded);
                },
                child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
              ),
            ),
          ),
        ),
      ],
    );

    Widget textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name(lang),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w700, color: context.textColor),
        ),
        const SizedBox(height: 3),
        RatingStars(rating: product.rating, size: 12, count: product.reviewsCount),
        const SizedBox(height: 5),
        PriceRow(price: product.price, oldPrice: product.oldPrice, priceSize: 14.5),
      ],
    );

    final card = InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailsScreen(productId: product.id))),
      child: horizontal
          ? Row(
              children: [
                SizedBox(width: 96, height: 96, child: image),
                const SizedBox(width: 12),
                Expanded(child: textBlock),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(aspectRatio: 1, child: image),
                const SizedBox(height: 8),
                textBlock,
              ],
            ),
    );

    if (horizontal) {
      return Container(
        width: width,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: const Color(0xFF2B1B75).withOpacity(context.isDark ? 0.2 : 0.05), blurRadius: 18, offset: const Offset(0, 8))],
        ),
        child: card,
      );
    }

    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: const Color(0xFF2B1B75).withOpacity(context.isDark ? 0.22 : 0.06), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: card,
      ),
    );
  }
}
