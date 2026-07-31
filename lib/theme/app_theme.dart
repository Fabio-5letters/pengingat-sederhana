import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: Color(0xFF1B4332),
      onPrimary: Color(0xFFF5F0E8),
      primaryContainer: Color(0xFF2D6A4F),
      onPrimaryContainer: Color(0xFFF5F0E8),
      secondary: Color(0xFFB45309),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFFF3E0),
      surface: Color(0xFFF5F0E8),
      onSurface: Color(0xFF1C1917),
      surfaceContainerHighest: Color(0xFFEDE7DC),
      onSurfaceVariant: Color(0xFF8A7F74),
      outline: Color(0x331C1917),
      outlineVariant: Color(0x1A1C1917),
      error: Color(0xFFC0392B),
      onError: Color(0xFFF5F0E8),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardColor: const Color(0xFFFDFBF7),
      dividerColor: const Color(0x1A1C1917),
      dialogTheme: const DialogThemeData(
        backgroundColor: Color(0xFFFDFBF7),
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.light().textTheme.apply(
              bodyColor: colorScheme.onSurface,
              displayColor: colorScheme.onSurface,
            ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: Color(0xFF40916C),
      onPrimary: Color(0xFF0D281A),
      primaryContainer: Color(0xFF1B4332),
      onPrimaryContainer: Color(0xFFA7D4B5),
      secondary: Color(0xFFD97706),
      onSecondary: Color(0xFF1C1917),
      secondaryContainer: Color(0xFF3E2A00),
      surface: Color(0xFF0D1117),
      onSurface: Color(0xFFE6EDF3),
      surfaceContainerHighest: Color(0xFF21262D),
      onSurfaceVariant: Color(0xFF8B949E),
      outline: Color(0x33E6EDF3),
      outlineVariant: Color(0xFF30363D),
      error: Color(0xFFEF4444),
      onError: Color(0xFF0D1117),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardColor: const Color(0xFF161B22),
      dividerColor: const Color(0xFF30363D),
      dialogTheme: const DialogThemeData(
        backgroundColor: Color(0xFF161B22),
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme.apply(
              bodyColor: colorScheme.onSurface,
              displayColor: colorScheme.onSurface,
            ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
        ),
      ),
    );
  }
}
