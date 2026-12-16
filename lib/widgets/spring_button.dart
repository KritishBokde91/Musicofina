import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Physics-based spring-animated button wrapper using a damped harmonic oscillator.
class SpringButton extends StatefulWidget {
  const SpringButton({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.90,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<SpringButton> createState() => _SpringButtonState();
}

class _SpringButtonState extends State<SpringButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _scale = 1.0;

  static const SpringDescription _spring = SpringDescription(
    mass: 1.0,
    stiffness: 340.0,
    damping: 18.0,
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this)
      ..addListener(() {
        setState(() {
          _scale = _controller.value;
        });
      });
    _controller.value = 1.0;
  }

  void _animateTo(double target) {
    final simulation = SpringSimulation(_spring, _scale, target, 0.0);
    _controller.animateWith(simulation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _animateTo(widget.pressedScale),
      onTapCancel: () => _animateTo(1.0),
      onTapUp: (_) {
        _animateTo(1.0);
        widget.onTap?.call();
      },
      child: Transform.scale(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}

/// Like button with underdamped spring bounce and radial particle burst.
class AnimatedHeartButton extends StatefulWidget {
  const AnimatedHeartButton({
    super.key,
    required this.isLiked,
    required this.onTap,
    this.size = 24,
    this.activeColor = const Color(0xFFFF5E7E),
  });

  final bool isLiked;
  final VoidCallback onTap;
  final double size;
  final Color activeColor;

  @override
  State<AnimatedHeartButton> createState() => _AnimatedHeartButtonState();
}

class _AnimatedHeartButtonState extends State<AnimatedHeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burstController;

  @override
  void initState() {
    super.initState();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedHeartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isLiked && widget.isLiked) {
      _burstController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SpringButton(
      pressedScale: 0.78,
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.size + 16,
        height: widget.size + 16,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _burstController,
              builder: (context, _) {
                if (_burstController.value == 0 ||
                    _burstController.value == 1) {
                  return const SizedBox.shrink();
                }
                return CustomPaint(
                  size: Size.square(widget.size + 16),
                  painter: _HeartBurstPainter(
                    progress: _burstController.value,
                    color: widget.activeColor,
                  ),
                );
              },
            ),
            Icon(
              widget.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: widget.size,
              color: widget.isLiked ? widget.activeColor : Colors.white70,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeartBurstPainter extends CustomPainter {
  _HeartBurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.5;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    final paint = Paint()..color = color.withValues(alpha: opacity);

    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * math.pi * 2;
      final r = maxR * Curves.easeOutCubic.transform(progress);
      final dotR = 2.5 * (1.0 - progress * 0.7);
      canvas.drawCircle(
        Offset(
          center.dx + math.cos(angle) * r,
          center.dy + math.sin(angle) * r,
        ),
        dotR,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeartBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
