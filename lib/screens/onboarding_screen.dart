import 'package:flutter/material.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'auth_screen.dart';
import 'root_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pc = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _finish() {
    final state = AppScope.of(context);
    state.completeOnboarding();
    final Widget next = (state.user != null || state.guest) ? const RootShell() : const AuthScreen(isRootEntry: true);
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, __, ___) => next,
      transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
    ));
  }

  void _next() {
    if (_index == 2) {
      _finish();
    } else {
      _pc.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _OnbData(
        title: L.t(context, 'onb1Title'),
        sub: L.t(context, 'onb1Sub'),
        gradient: AppColors.gradViolet,
        art: const _ShopArt(),
      ),
      _OnbData(
        title: L.t(context, 'onb2Title'),
        sub: L.t(context, 'onb2Sub'),
        gradient: AppColors.gradGreenBanner,
        art: const _TrackArt(),
      ),
      _OnbData(
        title: L.t(context, 'onb3Title'),
        sub: L.t(context, 'onb3Sub'),
        gradient: AppColors.gradBlue,
        art: const _PayArt(),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Row(
                children: [
                  const ZeroWordmark(size: 26),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(
                      foregroundColor: context.subText,
                      minimumSize: const Size(48, 48),
                    ),
                    child: Text(L.t(context, 'skip'), style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => pages[i],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _index == i ? 28 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _index == i ? AppColors.violet : AppColors.violet.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: GradientButton(
                  label: _index == 2 ? L.t(context, 'startNow') : L.t(context, 'next'),
                  icon: _index == 2 ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded,
                  onPressed: _next,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnbData extends StatelessWidget {
  final String title;
  final String sub;
  final Gradient gradient;
  final Widget art;
  const _OnbData({required this.title, required this.sub, required this.gradient, required this.art});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      child: Column(
        children: [
          Container(
            height: 340,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(36),
              boxShadow: [BoxShadow(color: gradient.colors.first.withOpacity(0.32), blurRadius: 30, offset: const Offset(0, 16))],
            ),
            child: art,
          ),
          const SizedBox(height: 30),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 25, fontWeight: FontWeight.w900, color: context.textColor, height: 1.35)),
          const SizedBox(height: 10),
          Text(sub, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: context.subText, height: 1.8)),
        ],
      ),
    );
  }
}

class _ShopArt extends StatelessWidget {
  const _ShopArt();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(26),
      child: Column(
        children: [
          _miniCard(Icons.headphones_rounded, 'AirPods Pro', '4,999'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _miniCard(Icons.watch_rounded, 'Smart Watch', '2,999')),
              const SizedBox(width: 12),
              Expanded(child: _miniCard(Icons.directions_run_rounded, 'Running', '1,799')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniCard(IconData icon, String name, String price) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white.withOpacity(0.25))),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.92), borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: AppColors.violet, size: 24),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                Text('$price EGP', style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w600, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackArt extends StatelessWidget {
  const _TrackArt();

  @override
  Widget build(BuildContext context) {
    final steps = [
      [Icons.check_circle_rounded, 'تم التأكيد'],
      [Icons.inventory_2_rounded, 'جاري التجهيز'],
      [Icons.local_shipping_rounded, 'تم الشحن'],
      [Icons.home_rounded, 'تم التوصيل'],
    ];
    return Padding(
      padding: const EdgeInsets.all(26),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(28), border: Border.all(color: Colors.white.withOpacity(0.25))),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(steps.length, (i) {
            final active = i < 3;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: active ? Colors.white : Colors.white.withOpacity(0.25), shape: BoxShape.circle),
                      child: Icon(steps[i][0] as IconData, size: 20, color: active ? AppColors.mintDeep : Colors.white),
                    ),
                    if (i < steps.length - 1)
                      Container(width: 2.5, height: 28, color: Colors.white.withOpacity(i < 2 ? 0.85 : 0.3)),
                  ],
                ),
                const SizedBox(width: 14),
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Text(
                    steps[i][1] as String,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: i == 2 ? FontWeight.w900 : FontWeight.w600, color: Colors.white),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _PayArt extends StatelessWidget {
  const _PayArt();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: AppColors.gradNavy,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.28), blurRadius: 24, offset: const Offset(0, 12))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const ZeroMark(size: 34, onGradient: true),
                    const SizedBox(width: 8),
                    const Text('ZerO Pay', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                    const Spacer(),
                    Icon(Icons.wifi_rounded, color: Colors.white.withOpacity(0.8), size: 22),
                  ],
                ),
                const SizedBox(height: 26),
                const Text('••••  ••••  ••••  4821', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20, letterSpacing: 2)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text('EMAD HAMDY', style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.8), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 1.2)),
                    const Spacer(),
                    Text('12/28', style: TextStyle(fontFamily: 'Cairo', color: Colors.white.withOpacity(0.8), fontSize: 11, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(18)),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_rounded, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('واجهة دفع تجريبية بدون أي بيانات حقيقية', style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w600, fontSize: 11.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
