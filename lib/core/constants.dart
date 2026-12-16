import 'package:material_ui/material_ui.dart';

abstract final class AppFonts {
  static const String inter = 'Inter';
  static const String spaceGrotesk = 'Space Grotesk';
}

abstract final class AppTypography {
  static const TextStyle playerSongTitle = TextStyle(
    fontFamily: AppFonts.inter,
    fontSize: 24,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle artistName = TextStyle(
    fontFamily: AppFonts.inter,
    fontSize: 15,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle playlistHeading = TextStyle(
    fontFamily: AppFonts.spaceGrotesk,
    fontSize: 30,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle songList = TextStyle(
    fontFamily: AppFonts.inter,
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle navigation = TextStyle(
    fontFamily: AppFonts.inter,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle playbackTimer = TextStyle(
    fontFamily: AppFonts.inter,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle heroHeading = TextStyle(
    fontFamily: AppFonts.spaceGrotesk,
    fontSize: 36,
    fontWeight: FontWeight.w600,
  );
}
