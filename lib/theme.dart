import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  static const violet = Color(0xFF6C4CF1);
  static const violetDeep = Color(0xFF4B2FD6);
  static const violetLight = Color(0xFF9B7BFF);
  static const blue = Color(0xFF4F7CFF);
  static const blueDeep = Color(0xFF17336B);
  static const navy = Color(0xFF0F1E3D);
  static const mint = Color(0xFF2EE6A6);
  static const mintDeep = Color(0xFF0FA97A);
  static const mintSoft = Color(0xFFE4FAF1);
  static const violetSoft = Color(0xFFEFEAFF);
  static const danger = Color(0xFFE5484D);
  static const amber = Color(0xFFFFB020);

  static const gradViolet = LinearGradient(
    colors: [Color(0xFF7C5CFF), Color(0xFF4F7CFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradVioletDeep = LinearGradient(
    colors: [Color(0xFF5B36F2), Color(0xFF7C5CFF), Color(0xFF4F7CFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradMint = LinearGradient(
    colors: [Color(0xFF17C98E), Color(0xFF2EE6A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradGreenBanner = LinearGradient(
    colors: [Color(0xFF0E9F77), Color(0xFF19C38E), Color(0xFF6CF0C2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradBlue = LinearGradient(
    colors: [Color(0xFF1B3B8F), Color(0xFF2F5FE0), Color(0xFF4F7CFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradNavy = LinearGradient(
    colors: [Color(0xFF101B36), Color(0xFF1B2C55)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

extension AppContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? const Color(0xFF0D0F1A) : const Color(0xFFF6F4FF);
  Color get card => isDark ? const Color(0xFF181B2E) : Colors.white;
  Color get textColor => isDark ? const Color(0xFFF3F1FF) : const Color(0xFF191634);
  Color get subText => isDark ? const Color(0xFFA3A6BF) : const Color(0xFF7A7890);
  Color get line => isDark ? const Color(0xFF2A2E48) : const Color(0xFFECE8F8);
  Color get glass => isDark ? Colors.white.withOpacity(0.07) : Colors.white.withOpacity(0.72);
  Color get softViolet => isDark ? const Color(0xFF231D45) : AppColors.violetSoft;
}

class AppTheme {
  static ThemeData light() => _build(false);
  static ThemeData dark() => _build(true);

  static ThemeData _build(bool dark) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.violet,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: AppColors.violet,
      secondary: AppColors.mint,
      surface: dark ? const Color(0xFF181B2E) : Colors.white,
    );
    final text = dark ? const Color(0xFFF3F1FF) : const Color(0xFF191634);
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Cairo',
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? const Color(0xFF0D0F1A) : const Color(0xFFF6F4FF),
      textTheme: ThemeData.light().textTheme.apply(fontFamily: 'Cairo', bodyColor: text, displayColor: text),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: text,
        centerTitle: true,
        systemOverlayStyle: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: text),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF181B2E) : Colors.white,
        hintStyle: TextStyle(color: dark ? const Color(0xFF7F839E) : const Color(0xFF9B99AE), fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: dark ? const Color(0xFF2A2E48) : const Color(0xFFECE8F8))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: dark ? const Color(0xFF2A2E48) : const Color(0xFFECE8F8))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.violet, width: 1.6)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.danger)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.danger, width: 1.4)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF2A2E48) : const Color(0xFF1F1B3A),
        contentTextStyle: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? const Color(0xFF151829) : Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: dark ? const Color(0xFF181B2E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
