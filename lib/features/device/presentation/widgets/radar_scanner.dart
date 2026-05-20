import 'dart:math' as math;
import 'package:flutter/material.dart';

class RadarScanner extends StatefulWidget {
  final bool isScanning;

  const RadarScanner({super.key, required this.isScanning});

  @override
  State<RadarScanner> createState() => _RadarScannerState();
}

class _RadarScannerState extends State<RadarScanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    if (widget.isScanning) {
      _rotationController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant RadarScanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !_rotationController.isAnimating) {
      _rotationController.repeat();
    } else if (!widget.isScanning && _rotationController.isAnimating) {
      _rotationController.stop();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 260,
      child: AnimatedBuilder(
        animation: _rotationController,
        builder: (context, child) {
          return CustomPaint(
            painter: RadarPainter(
              angle: widget.isScanning ? _rotationController.value * 2 * math.pi : 0.0,
              glowColor: Theme.of(context).colorScheme.primary,
              pulseVal: math.sin(_rotationController.value * math.pi * 2) * 0.15 + 0.85,
            ),
          );
        },
      ),
    );
  }
}

class RadarPainter extends CustomPainter {
  final double angle;
  final Color glowColor;
  final double pulseVal;

  RadarPainter({
    required this.angle,
    required this.glowColor,
    required this.pulseVal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2;

    // Paint for background circles
    final ringPaint = Paint()
      ..color = glowColor.withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 1. Draw Concentric Grid Rings
    canvas.drawCircle(center, maxRadius * 0.35, ringPaint);
    canvas.drawCircle(center, maxRadius * 0.65, ringPaint);
    canvas.drawCircle(center, maxRadius * 0.95, ringPaint);

    // 2. Draw Crosshairs (Dotted or light lines)
    final crossPaint = Paint()
      ..color = glowColor.withOpacity(0.04)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(center.dx - maxRadius, center.dy), Offset(center.dx + maxRadius, center.dy), crossPaint);
    canvas.drawLine(Offset(center.dx, center.dy - maxRadius), Offset(center.dx, center.dy + maxRadius), crossPaint);

    // 3. Draw Radar Core Pulse Glow
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          glowColor.withOpacity(0.25 * pulseVal),
          glowColor.withOpacity(0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 0.25))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxRadius * 0.25, corePaint);

    // 4. Draw Radar Sonar Sweep Ray (Sweep Gradient)
    if (angle > 0 || pulseVal > 0) {
      final sweepPaint = Paint()
        ..shader = SweepGradient(
          center: Alignment.center,
          colors: [
            glowColor.withOpacity(0.0),
            glowColor.withOpacity(0.18),
            glowColor.withOpacity(0.35),
            glowColor.withOpacity(0.0),
          ],
          stops: const [0.0, 0.7, 0.95, 1.0],
          transform: GradientRotation(angle - math.pi * 0.95),
        ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 0.95))
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, maxRadius * 0.95, sweepPaint);

      // Draw sweeping leading line
      final leadingLinePaint = Paint()
        ..color = glowColor.withOpacity(0.6)
        ..strokeWidth = 2.0
        ..shader = LinearGradient(
          colors: [glowColor.withOpacity(0.1), glowColor],
        ).createShader(Rect.fromPoints(
          center,
          Offset(
            center.dx + math.cos(angle) * maxRadius * 0.95,
            center.dy + math.sin(angle) * maxRadius * 0.95,
          ),
        ));
      
      canvas.drawLine(
        center,
        Offset(
          center.dx + math.cos(angle) * maxRadius * 0.95,
          center.dy + math.sin(angle) * maxRadius * 0.95,
        ),
        leadingLinePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) {
    return oldDelegate.angle != angle ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.pulseVal != pulseVal;
  }
}
