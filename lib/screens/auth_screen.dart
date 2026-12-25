import 'package:flutter/material.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'root_shell.dart';

class AuthScreen extends StatefulWidget {
  final bool isRootEntry;
  const AuthScreen({super.key, this.isRootEntry = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _hidePass = true;
  String? _error;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _isLogin = AppScope.of(context).user != null;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _goNext() {
    if (widget.isRootEntry) {
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const RootShell(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      ));
    } else {
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    final state = AppScope.of(context);
    String t(String k) => L.t(context, k);
    setState(() => _error = null);
    final email = _email.text.trim();
    final password = _password.text;
    if (!_isLogin) {
      if (_name.text.trim().isEmpty || email.isEmpty || _phone.text.trim().isEmpty || password.isEmpty || _confirm.text.isEmpty) {
        setState(() => _error = t('errRequired'));
        return;
      }
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
        setState(() => _error = t('errEmail'));
        return;
      }
      if (!RegExp(r'^[0-9+\s-]{8,15}$').hasMatch(_phone.text.trim())) {
        setState(() => _error = t('errPhone'));
        return;
      }
      if (password.length < 6) {
        setState(() => _error = t('errPassword'));
        return;
      }
      if (password != _confirm.text) {
        setState(() => _error = t('errMatch'));
        return;
      }
      // If there is an existing local account with the same email, just replace it.
      state.register(name: _name.text, email: email, phone: _phone.text, password: password);
      showSnack(context, t('welcomeTitle'), icon: Icons.verified_rounded);
      _goNext();
    } else {
      if (email.isEmpty || password.isEmpty) {
        setState(() => _error = t('errRequired'));
        return;
      }
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
        setState(() => _error = t('errEmail'));
        return;
      }
      final err = state.login(email: email, password: password);
      if (err != null) {
        setState(() => _error = t(err));
        if (err == 'errNoAccount') {
          setState(() => _isLogin = false);
        }
        return;
      }
      showSnack(context, t('welcomeBack'), icon: Icons.waving_hand_rounded);
      _goNext();
    }
  }

  void _guest() {
    final state = AppScope.of(context);
    state.continueAsGuest();
    _goNext();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final hasAccount = state.user != null;
    return Scaffold(
      body: Stack(
        children: [
          Positioned(top: -80, right: -70, child: _blob(240, AppColors.violet.withOpacity(0.16))),
          Positioned(top: 180, left: -90, child: _blob(220, AppColors.mint.withOpacity(0.16))),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (!widget.isRootEntry) CircleIconButton(icon: Icons.arrow_back_ios_new_rounded, size: 44, onTap: () => Navigator.of(context).maybePop()),
                      const Spacer(),
                      const ZeroWordmark(size: 26),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(gradient: AppColors.gradViolet, borderRadius: BorderRadius.circular(26), boxShadow: [BoxShadow(color: AppColors.violet.withOpacity(0.32), blurRadius: 24, offset: const Offset(0, 12))]),
                    child: const Center(child: ZeroMark(size: 52, onGradient: true)),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _isLogin ? L.t(context, 'welcomeBack') : L.t(context, 'createTitle'),
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 25, fontWeight: FontWeight.w900, color: context.textColor),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isLogin ? L.t(context, 'welcomeSub') : L.t(context, 'createSub'),
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: context.subText, height: 1.6),
                  ),
                  const SizedBox(height: 22),
                  GlassCard(
                    radius: 28,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(color: context.softViolet, borderRadius: BorderRadius.circular(18)),
                          child: Row(
                            children: [
                              Expanded(child: _tab(L.t(context, 'login'), _isLogin, () => setState(() { _isLogin = true; _error = null; }))),
                              Expanded(child: _tab(L.t(context, 'register'), !_isLogin, () => setState(() { _isLogin = false; _error = null; }))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (!_isLogin) ...[
                          _field(controller: _name, hint: L.t(context, 'fullName'), icon: Icons.person_outline_rounded),
                          const SizedBox(height: 12),
                        ],
                        _field(controller: _email, hint: L.t(context, 'email'), icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 12),
                        if (!_isLogin) ...[
                          _field(controller: _phone, hint: L.t(context, 'phone'), icon: Icons.phone_iphone_rounded, keyboardType: TextInputType.phone),
                          const SizedBox(height: 12),
                        ],
                        _field(
                          controller: _password,
                          hint: L.t(context, 'password'),
                          icon: Icons.lock_outline_rounded,
                          obscure: _hidePass,
                          suffix: IconButton(
                            onPressed: () => setState(() => _hidePass = !_hidePass),
                            icon: Icon(_hidePass ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20, color: context.subText),
                          ),
                        ),
                        if (!_isLogin) ...[
                          const SizedBox(height: 12),
                          _field(controller: _confirm, hint: L.t(context, 'confirmPassword'), icon: Icons.lock_outline_rounded, obscure: _hidePass),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.danger),
                                const SizedBox(width: 8),
                                Expanded(child: Text(_error!, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600))),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        GradientButton(
                          label: _isLogin ? L.t(context, 'login') : L.t(context, 'register'),
                          icon: _isLogin ? Icons.login_rounded : Icons.person_add_alt_1_rounded,
                          onPressed: _submit,
                        ),
                        if (_isLogin && !hasAccount)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              L.t(context, 'errNoAccount'),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: context.subText),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(child: Divider(color: context.line)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(L.t(context, 'or'), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: context.subText, fontWeight: FontWeight.w700)),
                      ),
                      Expanded(child: Divider(color: context.line)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SoftButton(
                    label: L.t(context, 'continueGuest'),
                    icon: Icons.explore_rounded,
                    onPressed: _guest,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    L.t(context, 'guestHint'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: context.subText, height: 1.7),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));

  Widget _tab(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? context.card : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: active ? [BoxShadow(color: AppColors.violet.withOpacity(0.12), blurRadius: 12, offset: const Offset(0, 4))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w800, color: active ? AppColors.violet : context.subText),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: context.textColor),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: AppColors.violet),
        suffixIcon: suffix,
      ),
    );
  }
}
