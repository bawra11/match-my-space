import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) => state = mode;
  void toggle() =>
      state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
}

final appThemeProvider = Provider<AppTheme>((ref) {
  return AppTheme();
});

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppTheme {
  AppTheme()
      : light = _buildTheme(Brightness.light),
        dark = _buildTheme(Brightness.dark);

  final ThemeData light;
  final ThemeData dark;

  static ThemeData _buildTheme(Brightness brightness) {
    // Match My Space website color scheme
    // Professional interior design palette with warm gold/amber primary and neutral grey secondary
    final isLight = brightness == Brightness.light;

    final colorScheme = isLight
        ? const ColorScheme.light(
            // Primary: Orange/amber (#F68F11)
            primary: Color(0xFFF68F11),
            onPrimary: Color(0xFFFFFFFF),
            primaryContainer: Color(0xFFFFE8D1),
            onPrimaryContainer: Color(0xFF8B4A00),

            // Secondary: Neutral grey (sophisticated, versatile)
            secondary: Color(0xFF616161),
            onSecondary: Color(0xFFFFFFFF),
            secondaryContainer: Color(0xFFE0E0E0),
            onSecondaryContainer: Color(0xFF424242),

            // Tertiary: Soft teal (fresh, modern)
            tertiary: Color(0xFF4A9B9B),
            onTertiary: Color(0xFFFFFFFF),
            tertiaryContainer: Color(0xFFE0F2F2),
            onTertiaryContainer: Color(0xFF1F4F4F),

            // Error
            error: Color(0xFFBA1A1A),
            onError: Color(0xFFFFFFFF),
            errorContainer: Color(0xFFFFDAD6),
            onErrorContainer: Color(0xFF410002),

            // Surface colors
            surface: Color(0xFFFAF9F6), // Warm off-white
            onSurface: Color(0xFF1C1B18),
            surfaceVariant: Color(0xFFE8E6E1),
            onSurfaceVariant: Color(0xFF48463F),

            // Background
            background: Color(0xFFFFFBF7), // Cream white
            onBackground: Color(0xFF1C1B18),

            // Outline
            outline: Color(0xFF7A7871),
            outlineVariant: Color(0xFFCBC9C2),

            // Shadow
            shadow: Color(0xFF000000),
            scrim: Color(0xFF000000),

            // Inverse
            inverseSurface: Color(0xFF31302C),
            onInverseSurface: Color(0xFFF4F0E9),
            inversePrimary: Color(0xFFFFB347),
          )
        : const ColorScheme.dark(
            // Primary: Brighter orange for dark mode
            primary: Color(0xFFFFB347),
            onPrimary: Color(0xFF4A2A00),
            primaryContainer: Color(0xFF8B5A00),
            onPrimaryContainer: Color(0xFFFFE8D1),

            // Secondary: Lighter neutral grey for dark mode
            secondary: Color(0xFF9E9E9E),
            onSecondary: Color(0xFF1C1C1C),
            secondaryContainer: Color(0xFF424242),
            onSecondaryContainer: Color(0xFFE0E0E0),

            // Tertiary: Lighter teal for dark mode
            tertiary: Color(0xFF6BCBCB),
            onTertiary: Color(0xFF003737),
            tertiaryContainer: Color(0xFF1F4F4F),
            onTertiaryContainer: Color(0xFFE0F2F2),

            // Error
            error: Color(0xFFFFB4AB),
            onError: Color(0xFF690005),
            errorContainer: Color(0xFF93000A),
            onErrorContainer: Color(0xFFFFDAD6),

            // Surface colors
            surface: Color(0xFF1C1B18),
            onSurface: Color(0xFFE6E1D9),
            surfaceVariant: Color(0xFF48463F),
            onSurfaceVariant: Color(0xFFCBC9C2),

            // Background
            background: Color(0xFF141310),
            onBackground: Color(0xFFE6E1D9),

            // Outline
            outline: Color(0xFF949289),
            outlineVariant: Color(0xFF48463F),

            // Shadow
            shadow: Color(0xFF000000),
            scrim: Color(0xFF000000),

            // Inverse
            inverseSurface: Color(0xFFE6E1D9),
            onInverseSurface: Color(0xFF31302C),
            inversePrimary: Color(0xFFF68F11),
          );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      scaffoldBackgroundColor: colorScheme.background,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      fontFamily: 'SF Pro Display',
    );

    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.lg,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.lg,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceVariant.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.3),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.lg,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        elevation: 8,
        showDragHandle: true,
        dragHandleSize: const Size(60, 5),
        dragHandleColor: colorScheme.outlineVariant,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentTextStyle: base.textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(fontWeight: FontWeight.w700),
      headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.35),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.35),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

