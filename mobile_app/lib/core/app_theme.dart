import 'package:material_ui/material_ui.dart';

class AppColors {
  static const creamBg = Color(0xFFFDF8EE);
  static const cardBg = Color(0xFFFAF1DC);
  static const deepTeal = Color(0xFF1B3B48);
  static const emerald = Color(0xFF0E9F6E);
  static const emeraldBright = Color(0xFF10B981);
  static const amber = Color(0xFFD97706);
  static const danger = Color(0xFFDC2626);
  static const textMuted = Color(0xFF5B6B73);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.creamBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.deepTeal,
      primary: AppColors.deepTeal,
      secondary: AppColors.emerald,
      surface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.deepTeal,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE7DEC8)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.deepTeal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
