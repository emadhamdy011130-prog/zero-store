import 'package:flutter/material.dart';
import '../models.dart';
import 'product_card.dart';

/// Responsive 2-column product grid that never overflows on narrow screens.
class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final int columns;
  const ProductGrid({super.key, required this.products, this.columns = 2});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 14.0;
        final w = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final extent = w + 102;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 16,
            mainAxisExtent: extent,
          ),
          itemBuilder: (_, i) => ProductCard(product: products[i]),
        );
      },
    );
  }
}
