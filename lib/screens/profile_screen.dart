import 'package:flutter/material.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  String? _error;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _email = TextEditingController();
    _phone = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final u = AppScope.of(context).user;
    _name.text = u?.name ?? '';
    _email.text = u?.email ?? '';
    _phone.text = u?.phone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final state = AppScope.of(context);
    String t(String k) => L.t(context, k);
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      setState(() => _error = t('errRequired'));
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(_email.text.trim())) {
      setState(() => _error = t('errEmail'));
      return;
    }
    if (!RegExp(r'^[0-9+\s-]{8,15}$').hasMatch(_phone.text.trim())) {
      setState(() => _error = t('errPhone'));
      return;
    }
    state.updateProfile(name: _name.text, email: _email.text, phone: _phone.text);
    showSnack(context, t('saved'), icon: Icons.check_circle_rounded);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.user;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(title: L.t(context, 'profile')),
            Expanded(
              child: user == null
                  ? EmptyState(
                      icon: Icons.person_outline_rounded,
                      title: L.t(context, 'guestAccount'),
                      subtitle: L.t(context, 'guestAccountSub'),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        Center(
                          child: Container(
                            width: 96,
                            height: 96,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(gradient: AppColors.gradViolet, shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.violet.withOpacity(0.32), blurRadius: 24, offset: const Offset(0, 12))]),
                            child: Text(
                              user.name.trim().isEmpty ? 'Z' : user.name.trim().characters.first.toUpperCase(),
                              style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(child: Text(user.name, style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w900, color: context.textColor))),
                        Center(child: Text(user.email, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: context.subText))),
                        const SizedBox(height: 22),
                        GlassCard(
                          radius: 26,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _field(_name, L.t(context, 'fullName'), Icons.person_outline_rounded, TextInputType.name),
                              const SizedBox(height: 12),
                              _field(_email, L.t(context, 'email'), Icons.mail_outline_rounded, TextInputType.emailAddress),
                              const SizedBox(height: 12),
                              _field(_phone, L.t(context, 'phone'), Icons.phone_iphone_rounded, TextInputType.phone),
                              if (_error != null) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.error_outline_rounded, size: 17, color: AppColors.danger),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(_error!, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600))),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 18),
                              SizedBox(
                                width: double.infinity,
                                child: GradientButton(label: L.t(context, 'save'), icon: Icons.check_rounded, onPressed: _save),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint, IconData icon, TextInputType type) {
    return TextField(
      controller: controller,
      keyboardType: type,
      style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.textColor),
      decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, size: 20, color: AppColors.violet)),
    );
  }
}
