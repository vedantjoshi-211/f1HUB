// =============================================================================
// BOX BOX — App Theme
// =============================================================================
// This file is the SINGLE SOURCE OF TRUTH for all UI design decisions.
// Every color, font, spacing, and style must be referenced from here.
// DO NOT hardcode colors or styles anywhere else in the app.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// =============================================================================
// COLOR PALETTE
// =============================================================================

class AppColors {
  AppColors._();

  // --- Backgrounds ---
  static const Color backgroundPrimary = Color(0xFF070707); // Grid Pit deep black
  static const Color backgroundSecondary = Color(0xFF0A0A0A); // Slightly lighter
  static const Color backgroundCard = Color(0xFF0F0F0F); // Card Surface
  static const Color backgroundElevated = Color(0xFF141414); // Elevated surface

  // --- Brand / Accent ---
  static const Color f1Red = Color(0xFFF51D31); // Grid Pit Neon Red
  static const Color f1RedDark = Color(0xFFC01525); // Darker red for shadows
  static const Color f1RedLight = Color(0xFFFF3347); // Lighter red for glow
  static const Color racingGold = Color(0xFFFFC906); // Gold accent (podium)
  static const Color racingSilver = Color(0xFFC0C0C0); // Silver accent (P2)
  static const Color racingBronze = Color(0xFFCD7F32); // Bronze accent (P3)
  static const Color tealAccent = Color(0xFF00D2BE); // Teal - safety car / green flag

  // --- Text ---
  static const Color textPrimary = Color(0xFFFFFFFF); // Pure White
  static const Color textSecondary = Color(0xFF8F8F8F); // Grid Pit Muted Grey
  static const Color textTertiary = Color(0xFF606060); // Darker text
  static const Color textOnRed = Color(0xFFFFFFFF); // Text on red bg

  // --- Dividers & Borders ---
  static const Color divider = Color(0xFF1F1F1F); // Grid Pit Border
  static const Color border = Color(0xFF1F1F1F);
  static const Color borderHighlight = Color(0xFF2A2A2A);

  // --- Status ---
  static const Color live = Color(0xFFFF3333); // LIVE red
  static const Color upcoming = Color(0xFF00D2BE); // Upcoming teal
  static const Color completed = Color(0xFF606060); // Completed grey
  static const Color safetyCarYellow = Color(0xFFFFC906);
  static const Color greenFlag = Color(0xFF00C853);
  static const Color redFlag = Color(0xFFE8002D);

  // --- Team Colors (used in standings) ---
  static const Color redBull = Color(0xFF3671C6);
  static const Color ferrari = Color(0xFFE8002D);
  static const Color mercedes = Color(0xFF27F4D2);
  static const Color mclaren = Color(0xFFFF8000);
  static const Color astonMartin = Color(0xFF358C75);
  static const Color alpine = Color(0xFF0093CC);
  static const Color haas = Color(0xFFB6BABD);
  static const Color williams = Color(0xFF64C4FF);
  static const Color kickSauber = Color(0xFF52E252);
  static const Color racingBulls = Color(0xFF6692FF);

  // --- Gradient Definitions ---
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A0A0A), Color(0xFF1A0000), Color(0xFF0A0A0A)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A0000), Color(0xFF070707)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF141414), Color(0xFF0F0F0F)],
  );

  static const LinearGradient redAccentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFE8002D), Color(0xFFB5001F)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFC906), Color(0xFFFF9800)],
  );
}

// =============================================================================
// TYPOGRAPHY
// =============================================================================

class AppTypography {
  AppTypography._();

  // Titillium Web — F1's official font family
  static TextStyle get displayLarge => GoogleFonts.titilliumWeb(
    fontSize: 40,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    letterSpacing: -1.0,
  );

  static TextStyle get displayMedium => GoogleFonts.titilliumWeb(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle get headlineLarge => GoogleFonts.titilliumWeb(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get headlineMedium => GoogleFonts.titilliumWeb(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get headlineSmall => GoogleFonts.titilliumWeb(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle get titleLarge => GoogleFonts.titilliumWeb(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle get titleMedium => GoogleFonts.titilliumWeb(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
  );

  static TextStyle get titleSmall => GoogleFonts.titilliumWeb(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static TextStyle get bodyLarge => GoogleFonts.titilliumWeb(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static TextStyle get bodyMedium => GoogleFonts.titilliumWeb(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static TextStyle get bodySmall => GoogleFonts.titilliumWeb(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
  );

  static TextStyle get labelLarge => GoogleFonts.titilliumWeb(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: 1.2,
  );

  static TextStyle get labelMedium => GoogleFonts.titilliumWeb(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
    letterSpacing: 1.0,
  );

  static TextStyle get labelSmall => GoogleFonts.titilliumWeb(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.textTertiary,
    letterSpacing: 0.8,
  );

  // Special styles
  static TextStyle get liveLabel => GoogleFonts.titilliumWeb(
    fontSize: 11,
    fontWeight: FontWeight.w900,
    color: AppColors.textOnRed,
    letterSpacing: 1.5,
  );

  static TextStyle get countdownNumber => GoogleFonts.titilliumWeb(
    fontSize: 20,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    letterSpacing: 2.0,
  );

  static TextStyle get tagline => GoogleFonts.titilliumWeb(
    fontSize: 16,
    fontWeight: FontWeight.w300,
    color: AppColors.textSecondary,
    letterSpacing: 4.0,
    fontStyle: FontStyle.italic,
  );

  static TextStyle get position => GoogleFonts.titilliumWeb(
    fontSize: 28,
    fontWeight: FontWeight.w900,
    color: AppColors.textPrimary,
    letterSpacing: -1.0,
  );
}

// =============================================================================
// SPACING & DIMENSIONS
// =============================================================================

class AppSpacing {
  AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  // Border radius
  static const double radiusSm = 8.0;
  static const double radiusMd = 12.0;
  static const double radiusLg = 16.0;
  static const double radiusXl = 20.0;
  static const double radiusCircular = 100.0;
}

// =============================================================================
// SHADOWS & GLOWS
// =============================================================================

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get redGlow => [
    BoxShadow(
      color: AppColors.f1Red.withOpacity(0.4),
      blurRadius: 20,
      spreadRadius: 2,
    ),
  ];

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.5),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get lightGlow => [
    BoxShadow(
      color: AppColors.f1Red.withOpacity(0.8),
      blurRadius: 30,
      spreadRadius: 8,
    ),
  ];
}

// =============================================================================
// THEME DATA
// =============================================================================

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.backgroundPrimary,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.f1Red,
      onPrimary: AppColors.textOnRed,
      secondary: AppColors.racingGold,
      onSecondary: Colors.black,
      surface: AppColors.backgroundSecondary,
      onSurface: AppColors.textPrimary,
      error: AppColors.f1Red,
    ),
    textTheme: TextTheme(
      displayLarge: AppTypography.displayLarge,
      displayMedium: AppTypography.displayMedium,
      headlineLarge: AppTypography.headlineLarge,
      headlineMedium: AppTypography.headlineMedium,
      headlineSmall: AppTypography.headlineSmall,
      titleLarge: AppTypography.titleLarge,
      titleMedium: AppTypography.titleMedium,
      titleSmall: AppTypography.titleSmall,
      bodyLarge: AppTypography.bodyLarge,
      bodyMedium: AppTypography.bodyMedium,
      bodySmall: AppTypography.bodySmall,
      labelLarge: AppTypography.labelLarge,
      labelMedium: AppTypography.labelMedium,
      labelSmall: AppTypography.labelSmall,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.backgroundPrimary,
      elevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      titleTextStyle: AppTypography.headlineSmall,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.backgroundSecondary,
      selectedItemColor: AppColors.f1Red,
      unselectedItemColor: AppColors.textTertiary,
    ),
    cardTheme: CardThemeData(
      color: AppColors.backgroundCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
    ),
    iconTheme: const IconThemeData(
      color: AppColors.textSecondary,
      size: 24,
    ),
  );

  /// System overlay style for full immersive dark UI
  static const SystemUiOverlayStyle systemOverlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.backgroundSecondary,
    systemNavigationBarIconBrightness: Brightness.light,
  );
}
