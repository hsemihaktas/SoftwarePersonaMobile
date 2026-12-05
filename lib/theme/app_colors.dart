import 'package:material_ui/material_ui.dart';

/// Google Material 3 nötr koyu tema (#121212 / #1E1E1E / #282828)
/// ve temiz açık tema renk paleti.
class AppColors {
  final bool isDark;

  const AppColors._(this.isDark);

  factory AppColors.of(BuildContext context) {
    return AppColors._(Theme.of(context).brightness == Brightness.dark);
  }

  // Arka plan ve yüzeyler
  Color get background =>
      isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA);
  Color get surface => isDark ? const Color(0xFF1E1E1E) : Colors.white;
  Color get surfaceVariant =>
      isDark ? const Color(0xFF282828) : const Color(0xFFF1F3F4);
  Color get border =>
      isDark ? const Color(0xFF2F2F2F) : const Color(0xFFE5E7EB);

  // Metinler
  Color get textPrimary =>
      isDark ? const Color(0xFFF3F3F3) : const Color(0xFF121212);
  Color get textSecondary =>
      isDark ? const Color(0xFFA3A3A3) : const Color(0xFF5F6368);

  // Vurgu ve aksiyonlar
  Color get accent => const Color(0xFFFBBF24);
  Color get primaryButtonBg =>
      isDark ? const Color(0xFFF3F3F3) : const Color(0xFF121212);
  Color get primaryButtonFg =>
      isDark ? const Color(0xFF121212) : Colors.white;
  Color get danger => const Color(0xFFEF4444);
  Color get success => const Color(0xFF22C55E);
}
