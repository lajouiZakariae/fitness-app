import 'package:material_ui/material_ui.dart';

/// Central color and component configuration for GokuFit.
/// Change these values to update the app's palette everywhere.
abstract final class AppTheme {
  static const background = Color(0xFF0D1B2A);
  static const card = Color(0xFF16283C);
  static const primary = Color(0xFFF57C00);
  static const secondary = Color(0xFF1565C0);
  static const cardBorder = Color(0xFF20354A);
  static const foreground = Color(0xFFEAF0F6);
  static const mutedForeground = Color(0xFF9EADBC);

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      onPrimary: Colors.white,
      secondary: secondary,
      onSecondary: Colors.white,
      surface: card,
      onSurface: foreground,
      error: Color(0xFFCF6679),
      onError: Colors.black,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: cardBorder),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: primary.withValues(alpha: 0.18),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
        color: states.contains(WidgetState.selected) ? primary : mutedForeground,
      )),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
        color: states.contains(WidgetState.selected) ? primary : mutedForeground,
      )),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: const BorderSide(color: primary),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      labelStyle: const TextStyle(color: mutedForeground),
      hintStyle: const TextStyle(color: mutedForeground),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: card,
      selectedColor: primary.withValues(alpha: 0.2),
      side: const BorderSide(color: cardBorder),
      labelStyle: const TextStyle(color: foreground),
      secondaryLabelStyle: const TextStyle(color: primary),
    ),
    dividerColor: cardBorder,
    iconTheme: const IconThemeData(color: mutedForeground),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: foreground),
      bodyMedium: TextStyle(color: foreground),
      bodySmall: TextStyle(color: mutedForeground),
      titleLarge: TextStyle(color: foreground),
      titleMedium: TextStyle(color: foreground),
      titleSmall: TextStyle(color: foreground),
      headlineSmall: TextStyle(color: foreground),
    ),
  );
}
