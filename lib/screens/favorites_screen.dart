import 'package:flutter/material.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../state.dart';
import '../widgets/common.dart';
import '../widgets/product_grid.dart';
import 'shop_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final products = kProducts.where((p) => state.isFavorite(p.id)).toList();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(title: '${L.t(context, 'favorites')} (${products.length})'),
            Expanded(
              child: products.isEmpty
                  ? EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: L.t(context, 'noFavorites'),
                      subtitle: L.t(context, 'noFavoritesSub'),
                      action: GradientButton(
                        label: L.t(context, 'startShopping'),
                        icon: Icons.storefront_rounded,
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(showBack: true))),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                      physics: const BouncingScrollPhysics(),
                      child: ProductGrid(products: products),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
