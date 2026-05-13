import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/life_area.dart';

class MoodArtPainter extends CustomPainter {
  final List<LifeAreaEntry> areas;
  final DateTime date;

  MoodArtPainter({required this.areas, required this.date});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(date.millisecondsSinceEpoch);
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.42;

    final avgScore = areas.isEmpty
        ? 5.0
        : areas.map((a) => a.score).reduce((a, b) => a + b) / areas.length;

    // Background
    final bgPaint = Paint()
      ..shader = ui.Gradient.radial(center, maxRadius * 1.4, [
        _bgColor(avgScore),
        const Color(0xFF0A0815),
      ]);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Stars
    final starPaint = Paint();
    for (int i = 0; i < 80; i++) {
      starPaint.color =
          Colors.white.withValues(alpha: rng.nextDouble() * 0.15 + 0.03);
      canvas.drawCircle(
        Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
        rng.nextDouble() * 1.2 + 0.3,
        starPaint,
      );
    }

    final total = areas.length;
    for (int i = 0; i < total; i++) {
      final area = areas[i];
      final config = kLifeAreas.firstWhere(
        (c) => c.id == area.areaId,
        orElse: () => kLifeAreas[i % kLifeAreas.length],
      );
      final angle = (2 * pi * i / total) - pi / 2;
      final orbRadius = (area.score / 10) * maxRadius * 0.55 + 18;
      final orbitDist = maxRadius * 0.44;
      final orbCenter = Offset(
        center.dx + cos(angle) * orbitDist,
        center.dy + sin(angle) * orbitDist,
      );

      // Glow
      canvas.drawCircle(
        orbCenter,
        orbRadius * 1.6,
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36)
          ..color = config.color.withValues(alpha: 0.2 + area.score / 10 * 0.2),
      );

      // Orb
      canvas.drawCircle(
        orbCenter,
        orbRadius,
        Paint()
          ..shader = ui.Gradient.radial(
            orbCenter - Offset(orbRadius * 0.3, orbRadius * 0.3),
            orbRadius,
            [
              Color.lerp(Colors.white, config.color, 0.35)!,
              config.color,
              Color.lerp(config.color, Colors.black, 0.4)!,
            ],
          ),
      );

      // Highlight
      canvas.drawCircle(
        orbCenter - Offset(orbRadius * 0.28, orbRadius * 0.28),
        orbRadius * 0.25,
        Paint()..color = Colors.white.withValues(alpha: 0.22),
      );
    }

    // Center golden orb
    final cs = 55 + avgScore * 5.5;
    canvas.drawCircle(
      center,
      cs * 1.5,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 45)
        ..color = const Color(0xFFFFD060).withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      center,
      cs,
      Paint()
        ..shader = ui.Gradient.radial(
          center - Offset(cs * 0.3, cs * 0.3),
          cs,
          [const Color(0xFFFFF3B0), const Color(0xFFFFD060), const Color(0xFFB8620A)],
        ),
    );
  }

  Color _bgColor(double avg) {
    if (avg >= 7) return const Color(0xFF1E0A38);
    if (avg >= 4) return const Color(0xFF0A1E38);
    return const Color(0xFF28081A);
  }

  @override
  bool shouldRepaint(MoodArtPainter old) =>
      old.areas != areas || old.date != date;
}
