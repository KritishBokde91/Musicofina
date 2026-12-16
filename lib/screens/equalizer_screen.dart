import 'package:material_ui/material_ui.dart';
import 'package:musicofina/core/constants.dart';
import 'package:musicofina/core/theme/app_theme.dart';
import 'package:musicofina/providers/player_provider.dart';
import 'package:musicofina/widgets/glass_pill.dart';
import 'package:provider/provider.dart';

class EqualizerScreen extends StatelessWidget {
  const EqualizerScreen({super.key});

  static const _bandLabels = ['60 Hz', '230 Hz', '910 Hz', '3.6 kHz', '14 kHz'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Studio Equalizer')),
      body: Consumer<PlayerProvider>(
        builder: (context, player, _) {
          final accent = player.palette.vibrant;
          final bands = player.eqBands;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Smooth Cubic Bezier Frequency Response Curve
                    GlassPill(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        height: 160,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _EqCurvePainter(
                            bands: bands,
                            accent: accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Presets',
                      style: AppTypography.songList.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PlayerProvider.eqPresets.keys.map((name) {
                        final active = player.eqPreset == name;
                        return ChoiceChip(
                          label: Text(name),
                          selected: active,
                          selectedColor: accent,
                          backgroundColor: AppColors.surfaceElevated,
                          labelStyle: AppTypography.navigation.copyWith(
                            color: active ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => player.applyEqPreset(name),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Frequency Bands',
                      style: AppTypography.songList.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(bands.length, (i) {
                        final val = bands[i];
                        return Expanded(
                          child: Column(
                            children: [
                              Text(
                                '${val >= 0 ? '+' : ''}${val.toStringAsFixed(1)}',
                                style: AppTypography.playbackTimer.copyWith(
                                  color: accent,
                                ),
                              ),
                              SizedBox(
                                height: 190,
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: Slider(
                                    value: val,
                                    min: -12,
                                    max: 12,
                                    activeColor: accent,
                                    onChanged: (v) => player.setEqBand(i, v),
                                  ),
                                ),
                              ),
                              Text(
                                _bandLabels[i],
                                style: AppTypography.playbackTimer.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EqCurvePainter extends CustomPainter {
  _EqCurvePainter({required this.bands, required this.accent});

  final List<double> bands;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    // Center 0dB reference line
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      Paint()
        ..color = Colors.white12
        ..strokeWidth = 1,
    );

    final points = <Offset>[];
    for (int i = 0; i < bands.length; i++) {
      final x = (i / (bands.length - 1)) * size.width;
      final norm = (bands[i] + 12.0) / 24.0;
      final y = size.height - norm * size.height;
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.35),
            accent.withValues(alpha: 0.02),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = accent,
    );

    for (final pt in points) {
      canvas.drawCircle(pt, 5, Paint()..color = Colors.white);
      canvas.drawCircle(pt, 3, Paint()..color = accent);
    }
  }

  @override
  bool shouldRepaint(covariant _EqCurvePainter oldDelegate) =>
      oldDelegate.bands != bands || oldDelegate.accent != accent;
}
