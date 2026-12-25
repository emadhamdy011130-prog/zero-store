import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'auth_screen.dart';
import 'onboarding_screen.dart';
import 'root_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.82, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _timer = Timer(const Duration(milliseconds: 1900), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final state = AppScope.of(context);
    Widget next;
    if (!state.onboarded) {
      next = const OnboardingScreen();
    } else if (state.user != null || state.guest) {
      next = const RootShell();
    } else {
      next = const AuthScreen(isRootEntry: true);
    }
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, __, ___) => next,
      transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
    ));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradVioletDeep),
        child: Stack(
          children: [
            // Soft decorative blobs
            Positioned(top: -70, right: -60, child: _blob(230, Colors.white.withOpacity(0.08))),
            Positioned(bottom: -90, left: -70, child: _blob(280, AppColors.mint.withOpacity(0.16))),
            Positioned(top: 130, left: -40, child: _blob(140, AppColors.blue.withOpacity(0.25))),
            SafeArea(
              child: Center(
                child: FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 132,
                          height: 132,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(38),
                            border: Border.all(color: Colors.white.withOpacity(0.28), width: 1.5),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.18), blurRadius: 40, offset: const Offset(0, 18))],
                          ),
                          child: const Center(child: ZeroMark(size: 92, onGradient: true)),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'ZerO',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 46, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1, letterSpacing: -1),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          L.t(context, 'tagline'),
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white.withOpacity(0.85)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 44,
              child: Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white.withOpacity(0.75)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}
