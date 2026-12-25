import 'dart:ui';
import 'package:flutter/material.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
import 'shop_screen.dart';

class RootShell extends StatelessWidget {
  const RootShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    const screens = [
      HomeScreen(),
      ShopScreen(),
      CartScreen(),
      OrdersScreen(),
      AccountScreen(),
    ];
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: state.tabIndex.clamp(0, 4), children: screens),
      bottomNavigationBar: _FloatingNav(
        index: state.tabIndex.clamp(0, 4),
        cartCount: state.cartCount,
        onTap: (i) {
          if (i == 2) {
            Navigator.of(context).push(_fadeRoute(const CartScreen(standalone: true)));
          } else {
            state.setTab(i);
          }
        },
      ),
    );
  }

  static Route<void> _fadeRoute(Widget page) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    );
  }
}

class _FloatingNav extends StatelessWidget {
  final int index;
  final int cartCount;
  final ValueChanged<int> onTap;
  const _FloatingNav({required this.index, required this.cartCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_rounded, Icons.home_outlined, 'home'),
      (Icons.grid_view_rounded, Icons.grid_view_outlined, 'explore'),
      (Icons.shopping_bag_rounded, Icons.shopping_bag_outlined, 'cart'),
      (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'orders'),
      (Icons.person_rounded, Icons.person_outline_rounded, 'account'),
    ];
    final isDark = context.isDark;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).padding.bottom > 0 ? 10 : 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 74,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF181B2E).withOpacity(0.92) : Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: isDark ? Colors.white.withOpacity(0.08) : Colors.white, width: 1.4),
              boxShadow: [
                BoxShadow(color: const Color(0xFF2B1B75).withOpacity(isDark ? 0.45 : 0.14), blurRadius: 28, offset: const Offset(0, 12)),
              ],
            ),
            child: Row(
              children: List.generate(items.length, (i) {
                final active = index == i;
                final item = items[i];
                if (i == 2) {
                  // Prominent center cart button.
                  return Expanded(
                    child: Semantics(
                      button: true,
                      label: L.t(context, 'cart'),
                      child: Center(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onTap(2),
                          child: SizedBox(
                            width: 56,
                            height: 64,
                            child: Center(
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.gradViolet,
                                      shape: BoxShape.circle,
                                      boxShadow: [BoxShadow(color: AppColors.violet.withOpacity(0.42), blurRadius: 16, offset: const Offset(0, 6))],
                                    ),
                                    child: Icon(item.$2, color: Colors.white, size: 25),
                                  ),
                                  if (cartCount > 0)
                                    Positioned(
                                      top: -3,
                                      right: -4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        constraints: const BoxConstraints(minWidth: 20),
                                        decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 1.5)),
                                        child: Text(
                                          cartCount > 99 ? '99+' : '$cartCount',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF063B2C), height: 1.3),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: active,
                    label: L.t(context, item.$3),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(i),
                      child: SizedBox(
                        height: 60,
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                            decoration: BoxDecoration(
                              color: active ? AppColors.violet.withOpacity(isDark ? 0.24 : 0.11) : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(active ? item.$1 : item.$2, size: 23, color: active ? AppColors.violet : context.subText),
                                const SizedBox(height: 1),
                                Text(
                                  L.t(context, item.$3),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 9.5,
                                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                    color: active ? AppColors.violet : context.subText,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
