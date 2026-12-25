import 'package:flutter/material.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'addresses_screen.dart';
import 'auth_screen.dart';
import 'favorites_screen.dart';
import 'order_details_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'shop_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    final isGuest = user == null;
    const target = 5000.0;
    final spend = state.monthlySpend;
    final progress = (spend / target).clamp(0.0, 1.0);
    final favCount = state.favorites.length;
    final points = (state.orders.fold<double>(0, (s, o) => s + o.total) * 0.05).round();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 130),
          physics: const BouncingScrollPhysics(),
          children: [
            Row(
              children: [
                Text(L.t(context, 'account'), style: TextStyle(fontFamily: 'Cairo', fontSize: 23, fontWeight: FontWeight.w900, color: context.textColor)),
                const Spacer(),
                const ZeroWordmark(size: 24),
              ],
            ),
            const SizedBox(height: 14),
            // Wallet-style gradient profile card
            Container(
              clipBehavior: Clip.antiAlias,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.gradVioletDeep,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: AppColors.violet.withOpacity(0.34), blurRadius: 28, offset: const Offset(0, 14))],
              ),
              child: Stack(
                children: [
                  Positioned(top: -60, right: -30, child: Container(width: 170, height: 170, decoration: BoxDecoration(color: Colors.white.withOpacity(0.09), shape: BoxShape.circle))),
                  Positioned(bottom: -70, left: -30, child: Container(width: 150, height: 150, decoration: BoxDecoration(color: AppColors.mint.withOpacity(0.14), shape: BoxShape.circle))),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5)),
                            child: isGuest
                                ? const Icon(Icons.person_rounded, color: Colors.white, size: 26)
                                : Text(
                                    user.name.trim().isEmpty ? 'Z' : user.name.trim().characters.first.toUpperCase(),
                                    style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isGuest ? L.t(context, 'guestAccount') : user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isGuest ? L.t(context, 'guestAccountSub') : user.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.82), fontSize: 11, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          if (!isGuest)
                            InkWell(
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), shape: BoxShape.circle),
                                child: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                              ),
                            ),
                        ],
                      ),
                      if (isGuest) ...[
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: GradientButton(
                            label: L.t(context, 'login'),
                            icon: Icons.login_rounded,
                            height: 46,
                            radius: 16,
                            gradient: const LinearGradient(colors: [Colors.white, Color(0xFFF0EBFF)]),
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AuthScreen())),
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      Text(L.t(context, 'monthlySpend'), style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.8), fontSize: 11.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              money(context, spend),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900, height: 1.1),
                            ),
                          ),
                          SizedBox(
                            width: 58,
                            height: 58,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 58,
                                  height: 58,
                                  child: CircularProgressIndicator(value: progress, strokeWidth: 6, backgroundColor: Colors.white.withOpacity(0.18), valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint), strokeCap: StrokeCap.round),
                                ),
                                Text('${(progress * 100).round()}%', style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('${(progress * 100).round()}% ${L.t(context, 'ofTarget')} ${money(context, target)}', style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.8), fontSize: 10.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(value: progress, minHeight: 5, backgroundColor: Colors.white.withOpacity(0.2), valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Mini analytics cards
            Row(
              children: [
                Expanded(child: _statCard(context, Icons.receipt_long_rounded, L.t(context, 'totalOrders'), '${state.orders.length}', AppColors.violet)),
                const SizedBox(width: 10),
                Expanded(child: _statCard(context, Icons.favorite_rounded, L.t(context, 'favorites'), '$favCount', AppColors.danger)),
                const SizedBox(width: 10),
                Expanded(child: _statCard(context, Icons.stars_rounded, L.t(context, 'points'), '$points', AppColors.mintDeep)),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: L.t(context, 'shopNow'),
                icon: Icons.storefront_rounded,
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ShopScreen(showBack: true))),
              ),
            ),
            const SizedBox(height: 20),
            // Dark blue transactions card (finance reference)
            Container(
              clipBehavior: Clip.antiAlias,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(gradient: AppColors.gradNavy, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: AppColors.navy.withOpacity(0.35), blurRadius: 26, offset: const Offset(0, 12))]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(L.t(context, 'recentTransactions'), style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: const Text('This month', style: TextStyle(fontFamily: 'Cairo', color: Colors.white70, fontSize: 9.5, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (state.orders.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(L.t(context, 'noTransactions'), style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.65), fontSize: 12.5)),
                      ),
                    )
                  else
                    ...state.orders.take(3).map((o) {
                      final status = o.statusIndexAt(DateTime.now());
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: o.id))),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white.withOpacity(0.06))),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(color: statusColor(status).withOpacity(0.22), borderRadius: BorderRadius.circular(14)),
                                  child: Icon(status == 3 ? Icons.check_rounded : Icons.shopping_bag_rounded, color: statusColor(status), size: 19),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('#${o.id}', style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
                                      Text('${L.t(context, 'status$status')} • ${formatOrderDate(o.createdAt)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.6), fontSize: 10)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text('- ${money(context, o.total)}', style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(height: 18),
            GlassCard(
              radius: 26,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: Column(
                children: [
                  _menuTile(context, Icons.person_outline_rounded, L.t(context, 'profile'), () {
                    if (isGuest) {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
                    } else {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
                    }
                  }),
                  Divider(height: 1, color: context.line),
                  _menuTile(context, Icons.location_on_outlined, L.t(context, 'addresses'), () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddressesScreen()))),
                  Divider(height: 1, color: context.line),
                  _menuTile(context, Icons.favorite_border_rounded, L.t(context, 'favorites'), () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FavoritesScreen()))),
                  Divider(height: 1, color: context.line),
                  _menuTile(context, Icons.settings_outlined, L.t(context, 'settings'), () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                  Divider(height: 1, color: context.line),
                  _menuTile(
                    context,
                    isGuest ? Icons.login_rounded : Icons.logout_rounded,
                    isGuest ? L.t(context, 'login') : L.t(context, 'logout'),
                    () {
                      if (isGuest) {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
                      } else {
                        _confirmLogout(context);
                      }
                    },
                    color: isGuest ? AppColors.violet : AppColors.danger,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text('${L.t(context, 'madeBy')} • ZerO v1.0.0', style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: context.subText)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(BuildContext context, IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: const Color(0xFF2B1B75).withOpacity(context.isDark ? 0.22 : 0.05), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withOpacity(0.14), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w900, color: context.textColor, height: 1.2)),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w600, color: context.subText)),
        ],
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String title, VoidCallback onTap, {Color? color}) {
    final c = color ?? AppColors.violet;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: c, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: color ?? context.textColor))),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.subText),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    final state = AppScope.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t(context, 'logout'), style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 18, color: context.textColor)),
        content: Text(L.t(context, 'logoutConfirm'), style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.subText, height: 1.7)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(L.t(context, 'cancel'), style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: context.subText)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              state.logout();
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthScreen(isRootEntry: true)), (r) => false);
            },
            child: Text(L.t(context, 'logout'), style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
