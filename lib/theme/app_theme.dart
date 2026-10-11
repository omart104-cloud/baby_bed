import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LullabyColors {
  // Primary brand (sage green)
  static const Color primary = Color(0xFF4B635A);
  static const Color primaryFixed = Color(0xFFCDE9DC);
  static const Color primaryFixedDim = Color(0xFFB2CCC1);
  static const Color primaryContainer = Color(0xFF8EA89D);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryFixed = Color(0xFF072018);
  static const Color onPrimaryFixedVariant = Color(0xFF344C43);
  static const Color onPrimaryContainer = Color(0xFF263D35);

  // Surface & Neutral tones
  static const Color surface = Color(0xFFFAF9F6);
  static const Color surfaceContainer = Color(0xFFEFEEEB);
  static const Color surfaceContainerLow = Color(0xFFF4F3F0);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerHigh = Color(0xFFE9E8E5);
  static const Color surfaceContainerHighest = Color(0xFFE3E2E0);
  static const Color surfaceVariant = Color(0xFFE3E2E0);
  static const Color surfaceDim = Color(0xFFDBDAD7);
  static const Color onSurface = Color(0xFF1A1C1A);
  static const Color onSurfaceVariant = Color(0xFF424845);
  static const Color outline = Color(0xFF727975);
  static const Color outlineVariant = Color(0xFFC2C8C4);
  static const Color inverseSurface = Color(0xFF2F312F);

  // Secondary brand (warm terracotta / clay)
  static const Color secondary = Color(0xFF845143);
  static const Color secondaryFixed = Color(0xFFFFDBD1);
  static const Color secondaryFixedDim = Color(0xFFF9B7A5);
  static const Color secondaryContainer = Color(0xFFFFBCAB);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryFixed = Color(0xFF341007);
  static const Color onSecondaryFixedVariant = Color(0xFF693A2E);
  static const Color onSecondaryContainer = Color(0xFF7B493C);

  // Tertiary brand (muted slate / olive)
  static const Color tertiary = Color(0xFF59605A);
  static const Color tertiaryFixed = Color(0xFFDDE4DC);
  static const Color tertiaryFixedDim = Color(0xFFC1C8C1);
  static const Color tertiaryContainer = Color(0xFF9DA49D);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color onTertiaryFixed = Color(0xFF171D18);
  static const Color onTertiaryFixedVariant = Color(0xFF414843);
  static const Color onTertiaryContainer = Color(0xFF333A35);

  // Error / Alert tones
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFF93000A);
}

class AppTheme {
  static ThemeData get theme {
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: LullabyColors.surface,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: LullabyColors.primary,
        onPrimary: LullabyColors.onPrimary,
        primaryContainer: LullabyColors.primaryContainer,
        onPrimaryContainer: LullabyColors.onPrimaryContainer,
        secondary: LullabyColors.secondary,
        onSecondary: LullabyColors.onSecondary,
        secondaryContainer: LullabyColors.secondaryContainer,
        onSecondaryContainer: LullabyColors.onSecondaryContainer,
        tertiary: LullabyColors.tertiary,
        onTertiary: LullabyColors.onTertiary,
        tertiaryContainer: LullabyColors.tertiaryContainer,
        onTertiaryContainer: LullabyColors.onTertiaryContainer,
        error: LullabyColors.error,
        onError: LullabyColors.onError,
        errorContainer: LullabyColors.errorContainer,
        onErrorContainer: LullabyColors.onErrorContainer,
        surface: LullabyColors.surface,
        onSurface: LullabyColors.onSurface,
        onSurfaceVariant: LullabyColors.onSurfaceVariant,
        outline: LullabyColors.outline,
        outlineVariant: LullabyColors.outlineVariant,
      ),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: GoogleFonts.plusJakartaSans(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: LullabyColors.onSurface,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: LullabyColors.onSurface,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: LullabyColors.onSurface,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: LullabyColors.onSurface,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          color: LullabyColors.onSurface,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: LullabyColors.onSurface,
        ),
        bodySmall: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: LullabyColors.tertiary,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: LullabyColors.onSurface,
        ),
        labelMedium: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: LullabyColors.tertiary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: LullabyColors.surface,
        indicatorColor: LullabyColors.primaryFixed.withValues(alpha: 0.6),
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shadowColor: const Color(0xFF2A3633).withValues(alpha: 0.12),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected
                ? LullabyColors.primary
                : LullabyColors.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected
                ? LullabyColors.primary
                : LullabyColors.onSurfaceVariant,
          );
        }),
      ),
    );
  }
}
