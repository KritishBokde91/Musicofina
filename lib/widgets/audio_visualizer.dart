import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:musicofina/models/music_models.dart';

/// 60fps audio-reactive visualizer using Exponential Moving Average (EMA) smoothing.
class AudioVisualizer extends StatefulWidget {
  const AudioVisualizer({
    super.key,
    required this.isPlaying,
    required this.accentColor,
    required this.bpm,
    this.style = VisualizerStyle.bars,
    this.height = 72,
    this.barCount = 32,
  });

  final bool isPlaying;
  final Color accentColor;
  final int bpm;
  final VisualizerStyle style;
  final double height;
  final int barCount;

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<double> _smoothed;
  double _phase = 0.0;

  @override
  void initState() {
    super.initState();
    _smoothed = List<double>.filled(widget.barCount, 0.08);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_tick);

    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AudioVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.barCount != _smoothed.length) {
      _smoothed = List<double>.filled(widget.barCount, 0.08);
    }
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      // Keep ticking briefly to decay smoothly, or let _tick settle
    }
  }

  void _tick() {
    // Advance phase proportional to BPM
    final speed = (widget.bpm / 100.0) * 0.085;
    if (widget.isPlaying) {
      _phase += speed;
    }

    const double alpha = 0.24; // EMA smoothing factor (fast attack, smooth decay)
    for (int i = 0; i < _smoothed.length; i++) {
      final norm = i / (_smoothed.length - 1);
      final double target;
      if (widget.isPlaying) {
        // Multi-harmonic envelope simulating bass/mid/treble energy
        final bassWeight = 1.0 - norm * 0.45;
        final w1 = math.sin(_phase * 2.1 + i * 0.45);
        final w2 = math.cos(_phase * 3.7 - i * 0.28);
        final w3 = math.sin(_phase * 5.3 + i * 0.9);
        final raw = (w1 * 0.45 + w2 * 0.35 + w3 * 0.20 + 1.0) * 0.5;
        target = (0.14 + raw * 0.82 * bassWeight).clamp(0.08, 1.0);
      } else {
        target = 0.06 + 0.02 * math.sin(i * 0.5);
      }
      _smoothed[i] = alpha * target + (1.0 - alpha) * _smoothed[i];
    }

    if (!widget.isPlaying && _smoothed.every((v) => v < 0.09)) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: CustomPaint(
          painter: _VisualizerPainter(
            levels: _smoothed,
            color: widget.accentColor,
            style: widget.style,
            repaint: _controller,
          ),
        ),
      ),
    );
  }
}

class _VisualizerPainter extends CustomPainter {
  _VisualizerPainter({
    required this.levels,
    required this.color,
    required this.style,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final List<double> levels;
  final Color color;
  final VisualizerStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    switch (style) {
      case VisualizerStyle.bars:
        _paintBars(canvas, size);
      case VisualizerStyle.wave:
        _paintWave(canvas, size);
      case VisualizerStyle.orb:
        _paintOrb(canvas, size);
    }
  }

  void _paintBars(Canvas canvas, Size size) {
    final count = levels.length;
    final totalSpacing = size.width * 0.36;
    final barWidth = (size.width - totalSpacing) / count;
    final gap = totalSpacing / (count - 1);

    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < count; i++) {
      final h = (levels[i] * size.height).clamp(4.0, size.height);
      final x = i * (barWidth + gap);
      final top = (size.height - h) / 2;

      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.95),
          Colors.white.withValues(alpha: 0.85),
          color.withValues(alpha: 0.45),
        ],
      ).createShader(Rect.fromLTWH(x, top, barWidth, h));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top, barWidth, h),
          Radius.circular(barWidth / 2),
        ),
        paint,
      );
    }
  }

  void _paintWave(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final path = Path();
    final mirrorPath = Path();

    for (int i = 0; i < levels.length; i++) {
      final x = (i / (levels.length - 1)) * size.width;
      final amp = levels[i] * (size.height * 0.45);
      final yTop = midY - amp;
      final yBot = midY + amp;

      if (i == 0) {
        path.moveTo(x, yTop);
        mirrorPath.moveTo(x, yBot);
      } else {
        final prevX = ((i - 1) / (levels.length - 1)) * size.width;
        final cx = (prevX + x) / 2;
        final prevAmp = levels[i - 1] * (size.height * 0.45);
        path.cubicTo(cx, midY - prevAmp, cx, yTop, x, yTop);
        mirrorPath.cubicTo(cx, midY + prevAmp, cx, yBot, x, yBot);
      }
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = color;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.35),
          color.withValues(alpha: 0.05),
        ],
      ).createShader(Offset.zero & size);

    final closed = Path.from(path)
      ..lineTo(size.width, midY)
      ..lineTo(0, midY)
      ..close();

    canvas.drawPath(closed, fillPaint);
    canvas.drawPath(path, stroke);
    canvas.drawPath(
      mirrorPath,
      stroke..color = color.withValues(alpha: 0.45),
    );
  }

  void _paintOrb(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) * 0.24;
    final avg = levels.reduce((a, b) => a + b) / levels.length;

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.25 + avg * 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(center, baseRadius * (1.2 + avg * 0.9), glowPaint);

    final ringPath = Path();
    for (int i = 0; i <= levels.length; i++) {
      final idx = i % levels.length;
      final angle = (i / levels.length) * math.pi * 2;
      final r = baseRadius + levels[idx] * (size.height * 0.24);
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        ringPath.moveTo(pt.dx, pt.dy);
      } else {
        ringPath.lineTo(pt.dx, pt.dy);
      }
    }
    ringPath.close();

    canvas.drawPath(
      ringPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _VisualizerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.style != style;
}

/// Compact 3-bar equalizer indicator for active track tiles and mini-player.
class MiniEqualizerBars extends StatefulWidget {
  const MiniEqualizerBars({
    super.key,
    required this.isPlaying,
    required this.color,
    this.size = 16,
  });

  final bool isPlaying;
  final Color color;
  final double size;

  @override
  State<MiniEqualizerBars> createState() => _MiniEqualizerBarsState();
}

class _MiniEqualizerBarsState extends State<MiniEqualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    if (widget.isPlaying) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant MiniEqualizerBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = widget.isPlaying ? _controller.value : 0.2;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _bar(0.35 + 0.65 * t),
              _bar(0.95 - 0.55 * t),
              _bar(0.45 + 0.50 * ((t + 0.5) % 1.0)),
            ],
          );
        },
      ),
    );
  }

  Widget _bar(double factor) {
    return Container(
      width: widget.size * 0.22,
      height: (widget.size * factor).clamp(3.0, widget.size),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
