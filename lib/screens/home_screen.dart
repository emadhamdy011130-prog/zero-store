import 'dart:async';
import 'package:flutter/material.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import '../widgets/product_grid.dart';
import 'shop_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController(viewportFraction: 0.94);
  Timer? _timer;
  int _banner = 0;
  String _cat = 'all';

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final next = (_banner + 1) % 3;
      _bannerController.animateToPage(next, duration: const Duration(milliseconds: 520), curve: Curves.easeOutCubic);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  void _openShop({String category = 'all', String sort = 'new', String? titleKey}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ShopScreen(initialCategory: category, initialSort: sort, showBack: true, titleOverride: titleKey == null ? null : L.t(context, titleKey)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final user = state.user;
    final greetingName = user != null && user.name.isNotEmpty ? user.name.split(' ').first : L.t(context, 'guest');

    final newProducts = [...kProducts]..sort((a, b) => b.arrival.compareTo(a.arrival));
    final arrivals = newProducts.take(6).toList();
    final best = [...kProducts]..sort((a, b) => b.sold.compareTo(a.sold));
    final topPicks = [...kProducts]..sort((a, b) => b.rating.compareTo(a.rating));
    final filtered = _cat == 'all' ? topPicks.take(4).toList() : kProducts.where((p) => p.category == _cat).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
          physics: const BouncingScrollPhysics(),
          children: [
            Row(
              children: [
                const ZeroWordmark(size: 27),
                const Spacer(),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleIconButton(
                      icon: Icons.notifications_none_rounded,
                      onTap: () => showSnack(context, L.t(context, 'notificationsSoon'), icon: Icons.notifications_rounded),
                    ),
                    Positioned(
                      top: 9,
                      right: 11,
                      child: Container(width: 9, height: 9, decoration: BoxDecoration(color: AppColors.mint, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5))),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${L.t(context, 'greeting')}، $greetingName 👋',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 23, fontWeight: FontWeight.w900, color: context.textColor, height: 1.35),
            ),
            const SizedBox(height: 2),
            Text(L.t(context, 'tagline'), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: context.subText)),
            const SizedBox(height: 16),
            // Search bar
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(showBack: true, focusSearch: true, titleOverride: ''))),
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.line),
                  boxShadow: [BoxShadow(color: const Color(0xFF2B1B75).withOpacity(context.isDark ? 0.2 : 0.05), blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, color: AppColors.violet, size: 22),
                    const SizedBox(width: 10),
                    Expanded(child: Text(L.t(context, 'searchHint'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: context.subText))),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(gradient: AppColors.gradViolet, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.tune_rounded, color: Colors.white, size: 18),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            // Animated banner carousel
            SizedBox(
              height: 196,
              child: PageView.builder(
                controller: _bannerController,
                itemCount: 3,
                padEnds: false,
                onPageChanged: (i) => setState(() => _banner = i),
                itemBuilder: (context, i) {
                  Widget child;
                  if (i == 0) {
                    child = _GreenBanner(onTap: () => _openShop(category: 'shoes'));
                  } else if (i == 1) {
                    child = _VioletBanner(onTap: () => _openShop(sort: 'new'));
                  } else {
                    child = _BlueBanner(onTap: () => _openShop(category: 'earbuds'));
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: child,
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  margin: const EdgeInsets.symmetric(horizontal: 3.5),
                  width: _banner == i ? 24 : 7,
                  height: 7,
                  decoration: BoxDecoration(color: _banner == i ? AppColors.violet : AppColors.violet.withOpacity(0.22), borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Category shortcut row
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: kCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) {
                  final c = kCategories[i];
                  final active = _cat == c.id;
                  return GestureDetector(
                    onTap: () => setState(() => _cat = c.id),
                    child: SizedBox(
                      width: 68,
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: active ? AppColors.gradViolet : null,
                              color: active ? null : context.card,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: active ? AppColors.violet.withOpacity(0.32) : const Color(0xFF2B1B75).withOpacity(context.isDark ? 0.25 : 0.06),
                                  blurRadius: 16,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: Icon(_catIcon(c.id), color: active ? Colors.white : AppColors.violet, size: 25),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            lang == 'ar' ? c.ar : c.en,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: active ? AppColors.violet : context.subText),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            SectionHeader(
              title: _cat == 'all' ? L.t(context, 'topPicks') : categoryName(_cat, lang),
              subtitle: _cat == 'all' ? L.t(context, 'featured') : null,
              actionLabel: L.t(context, 'viewAll'),
              onAction: () => _openShop(category: _cat, sort: _cat == 'all' ? 'rating' : 'new'),
            ),
            const SizedBox(height: 10),
            ProductGrid(products: filtered),
            const SizedBox(height: 22),
            SectionHeader(
              title: L.t(context, 'newArrivals'),
              subtitle: L.t(context, 'newArrivalsSub'),
              actionLabel: L.t(context, 'viewAll'),
              onAction: () => _openShop(sort: 'new'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 272,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: arrivals.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) => ProductCard(product: arrivals[i], width: 174),
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(
              title: L.t(context, 'bestSellers'),
              actionLabel: L.t(context, 'viewAll'),
              onAction: () => _openShop(sort: 'best'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 272,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: best.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) => ProductCard(product: best[i], width: 174),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _catIcon(String id) {
    switch (id) {
      case 'earbuds':
        return Icons.headphones_rounded;
      case 'watches':
        return Icons.watch_rounded;
      case 'shoes':
        return Icons.directions_run_rounded;
      case 'accessories':
        return Icons.backpack_rounded;
      case 'clothing':
        return Icons.checkroom_rounded;
      default:
        return Icons.grid_view_rounded;
    }
  }
}

class _GreenBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _GreenBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(gradient: AppColors.gradGreenBanner, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: AppColors.mintDeep.withOpacity(0.32), blurRadius: 24, offset: const Offset(0, 12))]),
      child: Stack(
        children: [
          Positioned(top: -50, left: -40, child: Container(width: 150, height: 150, decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), shape: BoxShape.circle))),
          Positioned(bottom: -60, right: 80, child: Container(width: 140, height: 140, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle))),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.22), borderRadius: BorderRadius.circular(20)),
                        child: const Text('ZerO Run', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        L.t(context, 'banner1Title'),
                        style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900, height: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Text(L.t(context, 'banner1Sub'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.9), fontSize: 11)),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: onTap,
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 10, offset: const Offset(0, 4))]),
                          child: Text(L.t(context, 'shopNow'), style: const TextStyle(fontFamily: 'Cairo', color: Color(0xFF0B6E54), fontSize: 12.5, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Transform.rotate(
                  angle: -0.12,
                  child: Container(
                    width: 108,
                    height: 108,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), color: Colors.white.withOpacity(0.92), border: Border.all(color: Colors.white, width: 3), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 10))]),
                    child: Image.asset('assets/images/products/running_shoe.jpg', fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VioletBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _VioletBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(gradient: AppColors.gradVioletDeep, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: AppColors.violet.withOpacity(0.32), blurRadius: 24, offset: const Offset(0, 12))]),
      child: Stack(
        children: [
          Positioned(top: -60, right: -30, child: Container(width: 160, height: 160, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle))),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.mint.withOpacity(0.25), borderRadius: BorderRadius.circular(20)),
                        child: const Text('New Collection', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFFB9FFE6), fontSize: 10.5, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 8),
                      Text(L.t(context, 'banner2Title'), style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, height: 1.2)),
                      const SizedBox(height: 4),
                      Text(L.t(context, 'banner2Sub'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.88), fontSize: 11)),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: onTap,
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                          child: Text(L.t(context, 'shopNow'), style: const TextStyle(fontFamily: 'Cairo', color: AppColors.violetDeep, fontSize: 12.5, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Transform.rotate(
                  angle: 0.1,
                  child: Container(
                    width: 110,
                    height: 110,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), color: Colors.white.withOpacity(0.92), border: Border.all(color: Colors.white, width: 3), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 18, offset: const Offset(0, 10))]),
                    child: Image.asset('assets/images/products/earbuds.jpg', fit: BoxFit.cover),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BlueBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _BlueBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(gradient: AppColors.gradBlue, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: AppColors.blue.withOpacity(0.32), blurRadius: 24, offset: const Offset(0, 12))]),
      child: Stack(
        children: [
          Positioned(top: -70, left: -30, child: Container(width: 170, height: 170, decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle))),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    const ZeroMark(size: 28, onGradient: true),
                    const SizedBox(width: 8),
                    Text(L.t(context, 'banner3Title'), style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.mint.withOpacity(0.22), borderRadius: BorderRadius.circular(20)),
                      child: const Text('10% Cashback', style: TextStyle(fontFamily: 'Cairo', color: Color(0xFFB9FFE6), fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradNavy,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.16)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 8))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.contactless_rounded, color: Colors.white, size: 22),
                          const Spacer(),
                          Text('ZerO PAY', style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.85), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text('••••  ••••  ••••  4821', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1.6)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Text(L.t(context, 'banner3Sub'), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.9), fontSize: 11))),
                    GestureDetector(
                      onTap: onTap,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.arrow_forward_rounded, color: AppColors.blueDeep, size: 19),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
