import 'package:flutter/material.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_grid.dart';

class ShopScreen extends StatefulWidget {
  final String initialCategory;
  final String initialSort;
  final bool showBack;
  final bool focusSearch;
  final String? titleOverride;

  const ShopScreen({
    super.key,
    this.initialCategory = 'all',
    this.initialSort = 'new',
    this.showBack = false,
    this.focusSearch = false,
    this.titleOverride,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late String _cat;
  late String _sort;
  String _price = 'all';
  final TextEditingController _search = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _cat = widget.initialCategory;
    _sort = widget.initialSort;
    if (widget.focusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    final q = _search.text.trim().toLowerCase();
    final lang = AppScope.of(context).lang;
    final list = kProducts.where((p) {
      if (_cat != 'all' && p.category != _cat) return false;
      if (_price == 'under1000' && p.price >= 1000) return false;
      if (_price == '1000-2000' && (p.price < 1000 || p.price > 2000)) return false;
      if (_price == 'over2000' && p.price <= 2000) return false;
      if (q.isNotEmpty) {
        final hay = '${p.nameAr} ${p.nameEn} ${p.descAr} ${p.descEn} ${p.brand} ${categoryName(p.category, 'ar')} ${categoryName(p.category, 'en')}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
    switch (_sort) {
      case 'priceLow':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'priceHigh':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'best':
        list.sort((a, b) => b.sold.compareTo(a.sold));
        break;
      default:
        list.sort((a, b) => b.arrival.compareTo(a.arrival));
    }
    // keep lang referenced for analyzer-friendly localized search
    if (lang.isEmpty) return list;
    return list;
  }

  String _sortLabel(BuildContext context) {
    switch (_sort) {
      case 'priceLow':
        return L.t(context, 'sortPriceLow');
      case 'priceHigh':
        return L.t(context, 'sortPriceHigh');
      case 'rating':
        return L.t(context, 'sortRating');
      case 'best':
        return L.t(context, 'sortBest');
      default:
        return L.t(context, 'sortNewest');
    }
  }

  String _priceLabel(BuildContext context) {
    switch (_price) {
      case 'under1000':
        return L.t(context, 'under1000');
      case '1000-2000':
        return L.t(context, 'between1000And2000');
      case 'over2000':
        return L.t(context, 'over2000');
      default:
        return L.t(context, 'allPrices');
    }
  }

  void _pickSort() {
    final options = ['new', 'best', 'rating', 'priceLow', 'priceHigh'];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(L.t(context, 'filterSort'), style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: context.textColor)),
              const SizedBox(height: 10),
              ...options.map((o) {
                final active = _sort == o;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _sort = o);
                  },
                  leading: Icon(active ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: active ? AppColors.violet : context.subText),
                  title: Text(_sortLabelFor(context, o), style: TextStyle(fontFamily: 'Cairo', fontWeight: active ? FontWeight.w800 : FontWeight.w600, fontSize: 14, color: context.textColor)),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  String _sortLabelFor(BuildContext context, String o) {
    switch (o) {
      case 'priceLow':
        return L.t(context, 'sortPriceLow');
      case 'priceHigh':
        return L.t(context, 'sortPriceHigh');
      case 'rating':
        return L.t(context, 'sortRating');
      case 'best':
        return L.t(context, 'sortBest');
      default:
        return L.t(context, 'sortNewest');
    }
  }

  void _pickPrice() {
    final options = ['all', 'under1000', '1000-2000', 'over2000'];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(L.t(context, 'priceFilter'), style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800, color: context.textColor)),
              const SizedBox(height: 10),
              ...options.map((o) {
                final active = _price == o;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _price = o);
                  },
                  leading: Icon(active ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: active ? AppColors.violet : context.subText),
                  title: Text(_priceLabelFor(context, o), style: TextStyle(fontFamily: 'Cairo', fontWeight: active ? FontWeight.w800 : FontWeight.w600, fontSize: 14, color: context.textColor)),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  String _priceLabelFor(BuildContext context, String o) {
    switch (o) {
      case 'under1000':
        return L.t(context, 'under1000');
      case '1000-2000':
        return L.t(context, 'between1000And2000');
      case 'over2000':
        return L.t(context, 'over2000');
      default:
        return L.t(context, 'allPrices');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final products = _filtered;
    final title = widget.titleOverride == null ? L.t(context, 'explore') : (widget.titleOverride!.isEmpty ? L.t(context, 'search') : widget.titleOverride!);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (widget.showBack)
              AppTopBar(title: title)
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Text(L.t(context, 'explore'), style: TextStyle(fontFamily: 'Cairo', fontSize: 23, fontWeight: FontWeight.w900, color: context.textColor)),
                    const Spacer(),
                    const ZeroWordmark(size: 24),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: TextField(
                controller: _search,
                focusNode: _focus,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.textColor),
                decoration: InputDecoration(
                  hintText: L.t(context, 'searchHint'),
                  prefixIcon: const Icon(Icons.search_rounded, size: 21, color: AppColors.violet),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () => setState(() => _search.clear()),
                          icon: Icon(Icons.close_rounded, size: 19, color: context.subText),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: kCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final c = kCategories[i];
                  final active = _cat == c.id;
                  return GestureDetector(
                    onTap: () => setState(() => _cat = c.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: active ? AppColors.gradViolet : null,
                        color: active ? null : context.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: active ? Colors.transparent : context.line),
                      ),
                      child: Text(
                        lang == 'ar' ? c.ar : c.en,
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: active ? Colors.white : context.subText),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _filterPill(icon: Icons.swap_vert_rounded, label: _sortLabel(context), onTap: _pickSort),
                  const SizedBox(width: 8),
                  _filterPill(icon: Icons.payments_outlined, label: _priceLabel(context), onTap: _pickPrice, active: _price != 'all'),
                  const Spacer(),
                  Text(
                    '${products.length} ${L.t(context, 'productsCount')}',
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w600, color: context.subText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: products.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: L.t(context, 'noProducts'),
                      subtitle: L.t(context, 'noProductsSub'),
                      action: SoftButton(
                        label: L.t(context, 'reset'),
                        icon: Icons.refresh_rounded,
                        onPressed: () => setState(() {
                          _search.clear();
                          _cat = 'all';
                          _price = 'all';
                          _sort = 'new';
                        }),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 130),
                      physics: const BouncingScrollPhysics(),
                      child: ProductGrid(products: products),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterPill({required IconData icon, required String label, required VoidCallback onTap, bool active = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.violet.withOpacity(0.12) : context.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: active ? AppColors.violet.withOpacity(0.4) : context.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: active ? AppColors.violet : context.subText),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w700, color: active ? AppColors.violet : context.textColor)),
          ],
        ),
      ),
    );
  }
}
