import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';

/// Core color tokens for Musicofina's obsidian dark theme.
abstract final class AppColors {
  static const Color background = Color(0xFF090A0F);
  static const Color surface = Color(0xFF12141D);
  static const Color surfaceElevated = Color(0xFF1A1D29);
  static const Color surfaceGlass = Color(0x99161924);
  static const Color pillBackground = Color(0xB31E2230);

  static const Color primary = Color(0xFF1ED760);
  static const Color secondary = Color(0xFF5CE1E6);
  static const Color accentViolet = Color(0xFF8A6CFF);
  static const Color coral = Color(0xFFFF5E7E);

  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFFA0A7B8);
  static const Color textMuted = Color(0xFF6B7280);

  static const Color borderSubtle = Color(0x1FFFFFFF);
  static const Color divider = Color(0x14FFFFFF);
}

/// Consistent spacing scale (4dp base unit).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Consistent corner radii.
abstract final class AppRadii {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 999;
}

/// Responsive layout breakpoints.
abstract final class AppBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;
}

/// Application ThemeData builder.
abstract final class AppTheme {
  static ThemeData dark({Color? dynamicAccent}) {
    final accent = dynamicAccent ?? AppColors.primary;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.dark(
        primary: accent,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        onPrimary: Colors.black,
        onSurface: AppColors.textPrimary,
      ),
      fontFamily: AppFonts.inter,
      textTheme: const TextTheme(
        displayLarge: AppTypography.heroHeading,
        headlineMedium: AppTypography.playlistHeading,
        titleLarge: AppTypography.playerSongTitle,
        bodyLarge: AppTypography.songList,
        bodyMedium: AppTypography.artistName,
        labelMedium: AppTypography.navigation,
        labelSmall: AppTypography.playbackTimer,
      ).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        inactiveTrackColor: Colors.white24,
        thumbColor: Colors.white,
        overlayColor: accent.withValues(alpha: 0.2),
        trackHeight: 3.5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      dividerColor: AppColors.divider,
    );
  }
}
