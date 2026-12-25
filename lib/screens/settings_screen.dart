import 'package:flutter/material.dart';
import '../l10n.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(title: L.t(context, 'settings')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                physics: const BouncingScrollPhysics(),
                children: [
                  GlassCard(
                    radius: 26,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(color: AppColors.violet.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.language_rounded, size: 19, color: AppColors.violet),
                            ),
                            const SizedBox(width: 10),
                            Text(L.t(context, 'language'), style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800, color: context.textColor)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _langOption(context, 'ar', 'العربية', 'Arabic', Icons.abc_rounded)),
                            const SizedBox(width: 10),
                            Expanded(child: _langOption(context, 'en', 'English', 'English', Icons.translate_rounded)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    radius: 26,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        SwitchListTile(
                          value: state.dark,
                          onChanged: (v) => state.setDark(v),
                          activeColor: Colors.white,
                          activeTrackColor: AppColors.violet,
                          contentPadding: EdgeInsets.zero,
                          secondary: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(color: AppColors.violet.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.dark_mode_outlined, size: 19, color: AppColors.violet),
                          ),
                          title: Text(L.t(context, 'darkMode'), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: context.textColor)),
                        ),
                        Divider(height: 1, color: context.line),
                        SwitchListTile(
                          value: state.notifications,
                          onChanged: (v) => state.setNotifications(v),
                          activeColor: Colors.white,
                          activeTrackColor: AppColors.violet,
                          contentPadding: EdgeInsets.zero,
                          secondary: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(color: AppColors.violet.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.notifications_none_rounded, size: 19, color: AppColors.violet),
                          ),
                          title: Text(L.t(context, 'notifications'), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: context.textColor)),
                          subtitle: Text(L.t(context, 'notificationsSub'), style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: context.subText)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    radius: 26,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const ZeroMark(size: 44),
                            const SizedBox(width: 10),
                            const ZeroWordmark(size: 24),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: context.softViolet, borderRadius: BorderRadius.circular(12)),
                              child: const Text('v1.0.0', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.violet)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(L.t(context, 'aboutText'), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, height: 1.8, color: context.subText)),
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(L.t(context, 'madeBy'), style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.violet)),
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

  Widget _langOption(BuildContext context, String code, String title, String sub, IconData icon) {
    final state = AppScope.of(context);
    final active = state.lang == code;
    return GestureDetector(
      onTap: () => state.setLanguage(code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: active ? AppColors.gradViolet : null,
          color: active ? null : context.softViolet,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: active ? Colors.white : AppColors.violet),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w800, color: active ? Colors.white : context.textColor)),
                  Text(sub, style: TextStyle(fontFamily: 'Cairo', fontSize: 10, fontWeight: FontWeight.w500, color: active ? Colors.white70 : context.subText)),
                ],
              ),
            ),
            if (active) const Icon(Icons.check_circle_rounded, color: Colors.white, size: 19),
          ],
        ),
      ),
    );
  }
}
