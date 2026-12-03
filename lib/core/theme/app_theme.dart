import 'package:flutter/material.dart';

/// 统一 Design Token（三项目共用，见方案 §3.1）。
///
/// 亮色 / 暗色两套取值，圆角、间距、字体统一。
class AppTokens {
  AppTokens._();

  // ── 亮色 ──
  static const Color lightBg = Color(0xFFFFFFFF);
  static const Color lightBgAlt = Color(0xFFF7F8FA);
  static const Color lightText = Color(0xFF111827);
  static const Color lightMuted = Color(0xFF6B7280);
  static const Color lightPrimary = Color(0xFF2563EB);
  static const Color lightSuccess = Color(0xFF16A34A);
  static const Color lightWarning = Color(0xFFD97706);
  static const Color lightDanger = Color(0xFFDC2626);
  static const Color lightBorder = Color(0xFFE5E7EB);

  // ── 暗色 ──
  static const Color darkBg = Color(0xFF0F1115);
  static const Color darkBgAlt = Color(0xFF16181D);
  static const Color darkText = Color(0xFFF3F4F6);
  static const Color darkMuted = Color(0xFF9CA3AF);
  static const Color darkPrimary = Color(0xFF3B82F6);
  /// 暗色实底填充（主按钮背景；白字 on #1D4ED8 = 6.70:1，过 WCAG AA）。
  /// 保留 darkPrimary 作文字/描边 accent，实底按钮用更深的 fill。
  static const Color darkPrimaryFill = Color(0xFF1D4ED8);
  static const Color darkSuccess = Color(0xFF22C55E);
  static const Color darkWarning = Color(0xFFF59E0B);
  static const Color darkDanger = Color(0xFFEF4444);
  static const Color darkBorder = Color(0xFF262A33);

  // ── 圆角 ──
  static const double radiusCard = 8;
  static const double radiusButton = 6;
  static const double radiusPill = 999;

  // ── 间距 ──
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 24;
  static const double space6 = 32;

  /// 系统字体栈（§3.1：-apple-system, "PingFang SC", "Microsoft YaHei", Inter, sans-serif）。
  static const List<String> fontFamilyFallback = [
    '-apple-system',
    'PingFang SC',
    'Microsoft YaHei',
    'Inter',
    'sans-serif',
  ];
}

class AppTheme {
  AppTheme._();

  // 主色（沿用 token）
  static const Color primaryColor = AppTokens.lightPrimary;
  static const Color secondaryColor = Color(0xFF8B5CF6);
  static const Color accentColor = Color(0xFF06B6D4);
  static const Color successColor = AppTokens.lightSuccess;
  static const Color warningColor = AppTokens.lightWarning;
  static const Color errorColor = AppTokens.lightDanger;

  /// 亮色主题（Design Token）
  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppTokens.lightPrimary,
      brightness: Brightness.light,
      primary: AppTokens.lightPrimary,
      surface: AppTokens.lightBg,
      onSurface: AppTokens.lightText,
      error: AppTokens.lightDanger,
    );
    return _build(scheme, AppTokens.lightBg, AppTokens.lightBgAlt,
        AppTokens.lightText, AppTokens.lightMuted, AppTokens.lightBorder,
        AppTokens.lightPrimary);
  }

  /// 暗色主题（Design Token）
  static ThemeData get darkTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppTokens.darkPrimary,
      brightness: Brightness.dark,
      primary: AppTokens.darkPrimary,
      surface: AppTokens.darkBg,
      onSurface: AppTokens.darkText,
      error: AppTokens.darkDanger,
    );
    return _build(scheme, AppTokens.darkBg, AppTokens.darkBgAlt,
        AppTokens.darkText, AppTokens.darkMuted, AppTokens.darkBorder,
        AppTokens.darkPrimaryFill);
  }

  /// 系统字体栈样式（§3.1，不用 google_fonts / Roboto）。
  static TextStyle _font({double? size, FontWeight? weight, Color? color}) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFamily: AppTokens.fontFamilyFallback.first,
      fontFamilyFallback: AppTokens.fontFamilyFallback.skip(1).toList(),
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    Color bg,
    Color bgAlt,
    Color text,
    Color muted,
    Color border,
    Color primaryFill,
  ) {
    // 标题 20/18/16，正文 14，辅助 12（§3.1）
    final textTheme = TextTheme(
      headlineMedium: _font(size: 28, weight: FontWeight.w700, color: text),
      headlineSmall: _font(size: 20, weight: FontWeight.w600, color: text),
      titleLarge: _font(size: 20, color: text),
      titleMedium: _font(size: 16, color: text),
      titleSmall: _font(size: 14, color: text),
      bodyLarge: _font(size: 14, color: text),
      bodyMedium: _font(size: 14, color: text),
      bodySmall: _font(size: 12, color: muted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      dividerColor: border,
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: text,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          side: BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryFill,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space4,
            vertical: AppTokens.space3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space4,
            vertical: AppTokens.space3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          borderSide: BorderSide(color: scheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space4,
          vertical: AppTokens.space3,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
      ),
    );
  }
}
