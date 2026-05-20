import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/life_area.dart';
import 'storage_service.dart';

class ImageGeneratorService {
  final StorageService _storage;

  ImageGeneratorService(this._storage);

  /// Returns the saved file path on mobile, null on web (live painter is used instead).
  Future<String?> generateMoodArt(
    String entryId,
    List<LifeAreaEntry> areas,
    DateTime date,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = Size(800, 800);

    _paint(canvas, size, areas, date);

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.toInt(), size.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) throw Exception('Failed to encode mood art image');

    if (kIsWeb) {
      // File system not available on web — SummaryScreen uses MoodArtPainter instead.
      return null;
    }

    final dir = await _storage.getMoodImagesDirectory();
    if (dir == null) return null;

    final file = File('$dir/$entryId.png');
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file.path;
  }

  void _paint(Canvas canvas, Size size, List<LifeAreaEntry> areas, DateTime date) {
    final rng = Random(date.millisecondsSinceEpoch);
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.42;

    // Background gradient
    final avgScore = areas.isEmpty
        ? 5.0
        : areas.map((a) => a.score).reduce((a, b) => a + b) / areas.length;
    final bgPaint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        maxRadius * 1.4,
        [
          _blendedBg(avgScore).withValues(alpha: 1.0),
          _blendedBg(avgScore).withValues(alpha: 0.7),
          const Color(0xFF1A1020),
        ],
        [0.0, 0.5, 1.0],
      );
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Ambient noise dots
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 120; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = rng.nextDouble() * 1.5 + 0.3;
      dotPaint.color = Colors.white.withValues(alpha: rng.nextDouble() * 0.12);
      canvas.drawCircle(Offset(x, y), r, dotPaint);
    }

    // Life area orbs positioned around a circle
    final totalAreas = areas.length;
    for (int i = 0; i < totalAreas; i++) {
      final area = areas[i];
      final config = kLifeAreas.firstWhere(
        (c) => c.id == area.areaId,
        orElse: () => kLifeAreas[i % kLifeAreas.length],
      );
      final angle = (2 * pi * i / totalAreas) - pi / 2;
      final orbRadius = (area.score / 10) * maxRadius * 0.55 + 20;
      final orbitDist = maxRadius * 0.45;
      final orbCenter = Offset(
        center.dx + cos(angle) * orbitDist,
        center.dy + sin(angle) * orbitDist,
      );

      // Outer glow
      final glowPaint = Paint()
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40)
        ..color = config.color.withValues(alpha: 0.18 + area.score / 10 * 0.22);
      canvas.drawCircle(orbCenter, orbRadius * 1.6, glowPaint);

      // Orb fill gradient
      final orbPaint = Paint()
        ..style = PaintingStyle.fill
        ..shader = ui.Gradient.radial(
          orbCenter - Offset(orbRadius * 0.3, orbRadius * 0.3),
          orbRadius,
          [
            Color.lerp(Colors.white, config.color, 0.4)!,
            config.color,
            Color.lerp(config.color, Colors.black, 0.35)!,
          ],
          [0.0, 0.5, 1.0],
        );
      canvas.drawCircle(orbCenter, orbRadius, orbPaint);

      // Specular highlight
      final hlPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white.withValues(alpha: 0.25);
      canvas.drawCircle(
        orbCenter - Offset(orbRadius * 0.28, orbRadius * 0.28),
        orbRadius * 0.28,
        hlPaint,
      );
    }

    // Center orb (overall wellness)
    final centerSize = 60 + avgScore * 6.0;
    final centerGlowPaint = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50)
      ..color = const Color(0xFFFFD580).withValues(alpha: 0.5);
    canvas.drawCircle(center, centerSize * 1.4, centerGlowPaint);

    final centerPaint = Paint()
      ..shader = ui.Gradient.radial(
        center - Offset(centerSize * 0.3, centerSize * 0.3),
        centerSize,
        [
          const Color(0xFFFFF3B0),
          const Color(0xFFFFD580),
          const Color(0xFFD4884A),
        ],
        [0.0, 0.5, 1.0],
      );
    canvas.drawCircle(center, centerSize, centerPaint);

    // Connecting lines (subtle)
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = Colors.white.withValues(alpha: 0.08);
    final totalLines = areas.length;
    for (int i = 0; i < totalLines; i++) {
      final angle = (2 * pi * i / totalLines) - pi / 2;
      final orbitDist = maxRadius * 0.45;
      final end = Offset(
        center.dx + cos(angle) * orbitDist,
        center.dy + sin(angle) * orbitDist,
      );
      canvas.drawLine(center, end, linePaint);
    }

    // Date text
    final dateStr =
        '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
    final tp = TextPainter(
      text: TextSpan(
        text: dateStr,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 16,
          letterSpacing: 2,
          fontWeight: FontWeight.w300,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, size.height * 0.88));
  }

  Color _blendedBg(double avgScore) {
    if (avgScore >= 7) return const Color(0xFF1E0F30);
    if (avgScore >= 4) return const Color(0xFF0F1E30);
    return const Color(0xFF200F1A);
  }
}
