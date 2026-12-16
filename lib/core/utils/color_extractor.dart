import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Extracted color pair from an album artwork image.
class ExtractedPalette {
  const ExtractedPalette({
    required this.vibrant,
    required this.mutedDark,
  });

  final Color vibrant;
  final Color mutedDark;
}

/// Extracts vibrant and dark-muted colors from asset images with an LRU-like cache.
abstract final class ColorExtractor {
  static final Map<String, ExtractedPalette> _cache = HashMap();

  static const ExtractedPalette fallback = ExtractedPalette(
    vibrant: Color(0xFF1ED760),
    mutedDark: Color(0xFF15221D),
  );

  /// Decodes a downsampled 28x28 version of [assetPath] and scores pixels by
  /// saturation and mid-luminance to select a vibrant accent and dark backdrop.
  static Future<ExtractedPalette> fromAsset(String assetPath) async {
    final cached = _cache[assetPath];
    if (cached != null) return cached;

    try {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: 28,
        targetHeight: 28,
      );
      final frame = await codec.getNextFrame();
      final byteData = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      frame.image.dispose();
      codec.dispose();

      if (byteData == null) return fallback;

      final bytes = byteData.buffer.asUint8List();
      double bestScore = -1;
      Color bestVibrant = fallback.vibrant;

      double sumR = 0, sumG = 0, sumB = 0;
      int count = 0;

      for (int i = 0; i + 3 < bytes.length; i += 4) {
        final r = bytes[i];
        final g = bytes[i + 1];
        final b = bytes[i + 2];
        final a = bytes[i + 3];
        if (a < 128) continue;

        sumR += r;
        sumG += g;
        sumB += b;
        count++;

        final color = Color.fromARGB(255, r, g, b);
        final hsl = HSLColor.fromColor(color);
        final satScore = hsl.saturation;
        final lightScore = 1.0 - (hsl.lightness - 0.52).abs() * 2.0;
        final score = satScore * 0.75 + lightScore.clamp(0.0, 1.0) * 0.25;

        if (score > bestScore && hsl.lightness > 0.22 && hsl.lightness < 0.78) {
          bestScore = score;
          bestVibrant = color;
        }
      }

      if (count == 0) return fallback;

      // Boost saturation slightly if image is very monochromatic (e.g., misty mountains)
      final vibrantHsl = HSLColor.fromColor(bestVibrant);
      final boostedVibrant = vibrantHsl.saturation < 0.25
          ? const Color(0xFF5CE1E6)
          : vibrantHsl
              .withSaturation((vibrantHsl.saturation * 1.15).clamp(0.35, 0.92))
              .withLightness(vibrantHsl.lightness.clamp(0.45, 0.65))
              .toColor();

      final avgColor = Color.fromARGB(
        255,
        (sumR / count).round(),
        (sumG / count).round(),
        (sumB / count).round(),
      );
      final avgHsl = HSLColor.fromColor(avgColor);
      final mutedDark = avgHsl
          .withSaturation((avgHsl.saturation * 0.6).clamp(0.12, 0.48))
          .withLightness(0.14)
          .toColor();

      final result = ExtractedPalette(
        vibrant: boostedVibrant,
        mutedDark: mutedDark,
      );
      _cache[assetPath] = result;
      return result;
    } catch (_) {
      return fallback;
    }
  }
}
