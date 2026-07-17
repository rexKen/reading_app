import 'package:flutter/material.dart';

/// 应用主题令牌（对应参考项目的 app_ui 分包，这里内联为单文件）。
class AppTheme {
  const AppTheme._();

  static const Color primary = Color(0xFF3D5CFF);
  static const Color background = Color(0xFFF5F7FB);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  /// 难度对应的展示色。
  static Color difficultyColor(String difficulty) => switch (difficulty) {
        'beginner' => const Color(0xFF22C55E),
        'intermediate' => const Color(0xFFF59E0B),
        'advanced' => const Color(0xFFEF4444),
        _ => Colors.grey,
      };
}
