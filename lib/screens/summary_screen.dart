import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../models/journal_entry.dart';
import '../widgets/mood_art_painter.dart';
import '../widgets/wheel_of_life_chart.dart';

class SummaryScreen extends StatelessWidget {
  final JournalEntry entry;

  const SummaryScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('MMMM d, yyyy').format(entry.date)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mood art
            _MoodArtSection(entry: entry),
            const SizedBox(height: 24),

            // Wheel of Life
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Your Wheel of Life',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: WheelOfLifeChart(areas: entry.areas, size: 260),
            ),
            const SizedBox(height: 24),

            // Area breakdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Area Scores',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 12),
            ...entry.areas.map((area) {
              final config = kLifeAreas.firstWhere(
                (c) => c.id == area.areaId,
                orElse: () => kLifeAreas.first,
              );
              return _AreaRow(
                config: config,
                score: area.score,
                text: area.text,
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _MoodArtSection extends StatelessWidget {
  final JournalEntry entry;

  const _MoodArtSection({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: entry.moodImagePath != null &&
              File(entry.moodImagePath!).existsSync()
          ? Image.file(
              File(entry.moodImagePath!),
              fit: BoxFit.cover,
              width: double.infinity,
            )
          : CustomPaint(
              painter: MoodArtPainter(areas: entry.areas, date: entry.date),
              child: Container(),
            ),
    );
  }
}

class _AreaRow extends StatelessWidget {
  final LifeAreaConfig config;
  final double score;
  final String text;

  const _AreaRow({
    required this.config,
    required this.score,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: config.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(config.icon, color: config.color, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(config.name,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: config.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  score.toStringAsFixed(1),
                  style: TextStyle(
                    color: config.color,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: score / 10,
              minHeight: 5,
              backgroundColor: config.color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation(config.color),
            ),
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
