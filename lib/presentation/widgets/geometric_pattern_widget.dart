import 'dart:math' as math;

import 'package:flutter/material.dart';

class GeometricPatternWidget extends StatelessWidget {
  const GeometricPatternWidget({
    super.key,
    this.color,
    this.opacity = 0.08,
    this.cellSize = 64,
  });

  final Color? color;
  final double opacity;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: IslamicGeometricPainter(
        patternColor: color ?? Theme.of(context).colorScheme.secondary,
        opacity: opacity,
        cellSize: cellSize,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class IslamicGeometricPainter extends CustomPainter {
  const IslamicGeometricPainter({
    required this.patternColor,
    required this.opacity,
    required this.cellSize,
  });

  final Color patternColor;
  final double opacity;
  final double cellSize;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = patternColor.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (double y = -cellSize; y < size.height + cellSize; y += cellSize) {
      for (double x = -cellSize; x < size.width + cellSize; x += cellSize) {
        _drawStar(
          canvas,
          Offset(x + cellSize / 2, y + cellSize / 2),
          cellSize * 0.32,
          paint,
        );
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final angle = (math.pi / 8) * i - math.pi / 2;
      final pointRadius = i.isEven ? radius : radius * 0.42;
      final point = Offset(
        center.dx + math.cos(angle) * pointRadius,
        center.dy + math.sin(angle) * pointRadius,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, radius * 0.24, paint);
    canvas.drawLine(
      center.translate(-radius, 0),
      center.translate(radius, 0),
      paint,
    );
    canvas.drawLine(
      center.translate(0, -radius),
      center.translate(0, radius),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant IslamicGeometricPainter oldDelegate) {
    return patternColor != oldDelegate.patternColor ||
        opacity != oldDelegate.opacity ||
        cellSize != oldDelegate.cellSize;
  }
}
