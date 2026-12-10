import 'package:flutter/material.dart';

/// Design tokens for the whole site. Change [seed] and [accent] and everything
/// else — buttons, chips, gradients, timeline — follows.
abstract final class AppTheme {
  static const Color seed = Color(0xFF5B6CFF); // TODO: your brand colour
  static const Color accent = Color(0xFF22D3EE);

  /// Widest the content ever gets; the page centres inside this.
  static const double maxContentWidth = 1160;

  /// Height of the floating top navigation.
  static const double navHeight = 72;

  static const double radiusSm = 10;
  static const double radiusMd = 18;
  static const double radiusLg = 28;

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 420);

  static ThemeData light() => _base(
    ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    ).copyWith(
      secondary: const Color(0xFF0E9AB5),
      surface: const Color(0xFFF7F8FC),
      onSurface: const Color(0xFF0D1220),
      surfaceContainerLowest: Colors.white,
      surfaceContainer: Colors.white,
      surfaceContainerHigh: const Color(0xFFEDEFF7),
      outlineVariant: const Color(0xFFDCE0EC),
    ),
  );

  static ThemeData dark() => _base(
    ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark).copyWith(
      primary: const Color(0xFF9AA5FF),
      secondary: accent,
      surface: const Color(0xFF0A0D16),
      onSurface: const Color(0xFFE7EAF3),
      surfaceContainerLowest: const Color(0xFF0D1119),
      surfaceContainer: const Color(0xFF121826),
      surfaceContainerHigh: const Color(0xFF192030),
      outlineVariant: const Color(0xFF232B3D),
    ),
  );

  static ThemeData _base(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: _text(base.textTheme, scheme),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(color: scheme.onSurface.withValues(alpha: 0.75)),
      chipTheme: ChipThemeData(
        backgroundColor: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : scheme.primary.withValues(alpha: 0.06),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: TextStyle(
          fontSize: 12.5,
          height: 1.1,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface.withValues(alpha: 0.85),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: const StadiumBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm + 2),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          side: BorderSide(color: scheme.outlineVariant),
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm + 2),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        textStyle: TextStyle(color: scheme.onInverseSurface, fontSize: 12),
      ),
    );
  }

  /// Slightly tighter tracking than stock Material — reads better at display
  /// sizes. Swap `fontFamily` here (or add google_fonts) to change the type.
  static TextTheme _text(TextTheme t, ColorScheme scheme) {
    final onSurface = scheme.onSurface;
    final muted = onSurface.withValues(alpha: 0.68);
    return t
        .apply(displayColor: onSurface, bodyColor: onSurface)
        .copyWith(
          displayLarge: t.displayLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -2,
            height: 1.02,
          ),
          displayMedium: t.displayMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -1.6,
            height: 1.05,
          ),
          displaySmall: t.displaySmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -1.2,
            height: 1.08,
          ),
          headlineMedium: t.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
          headlineSmall: t.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          titleLarge: t.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          bodyLarge: t.bodyLarge?.copyWith(height: 1.6, color: muted),
          bodyMedium: t.bodyMedium?.copyWith(height: 1.6, color: muted),
          labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        );
  }

  /// Brand gradient used by the hero, section eyebrows and cover art.
  static LinearGradient brandGradient(ColorScheme scheme) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [scheme.primary, scheme.secondary],
  );
}

/// `context.colors` / `context.text` — shorter than `Theme.of(context)`.
extension ThemeX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
