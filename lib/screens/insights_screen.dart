import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../providers/journal_provider.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JournalProvider>();
    final entries = provider.entries;

    if (entries.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Insights')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.insights_rounded,
                  size: 72, color: AppTheme.textLight),
              const SizedBox(height: 16),
              Text('No data yet',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                'Journal for a few days to see your trends here.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Average scores card
          _AvgScoresCard(entries: entries),
          const SizedBox(height: 16),

          // Trend chart (last 7 entries overall score)
          if (entries.length >= 2) ...[
            Text('Overall Score Trend',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            _TrendChart(entries: entries.take(14).toList().reversed.toList()),
            const SizedBox(height: 24),
          ],

          // Per-area trend
          Text('Area Trends (last 7)',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          _AreaTrendTable(entries: entries.take(7).toList()),
        ],
      ),
    );
  }
}

class _AvgScoresCard extends StatelessWidget {
  final List entries;

  const _AvgScoresCard({required this.entries});

  @override
  Widget build(BuildContext context) {
    final areaAverages = <String, List<double>>{};
    for (final e in entries) {
      for (final a in e.areas) {
        areaAverages.putIfAbsent(a.areaId, () => []).add(a.score);
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Average Scores', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ...kLifeAreas.map((config) {
            final scores = areaAverages[config.id] ?? [];
            final avg = scores.isEmpty
                ? 0.0
                : scores.reduce((a, b) => a + b) / scores.length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: config.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Icon(config.icon, color: config.color, size: 14),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: Text(config.name,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ),
                  Expanded(
                    flex: 5,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: avg / 10,
                        minHeight: 6,
                        backgroundColor: config.color.withValues(alpha: 0.12),
                        valueColor: AlwaysStoppedAnimation(config.color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    avg.toStringAsFixed(1),
                    style: TextStyle(
                      color: config.color,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  final List entries;

  const _TrendChart({required this.entries});

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (int i = 0; i < entries.length; i++) {
      spots.add(FlSpot(i.toDouble(), entries[i].averageScore));
    }

    return Container(
      height: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: 10,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 5,
            getDrawingHorizontalLine: (_) =>
                const FlLine(color: AppTheme.divider, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 5,
                reservedSize: 28,
                getTitlesWidget: (v, _) => Text(
                  v.toInt().toString(),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (v, _) {
                  final idx = v.toInt();
                  if (idx < 0 || idx >= entries.length) return const SizedBox();
                  return Text(
                    DateFormat('d/M').format(entries[idx].date),
                    style: Theme.of(context).textTheme.labelSmall,
                  );
                },
              ),
            ),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppTheme.primary,
              barWidth: 2.5,
              dotData: FlDotData(
                show: true,
                getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                  radius: 3,
                  color: AppTheme.primary,
                  strokeWidth: 0,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.primary.withValues(alpha: 0.08),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AreaTrendTable extends StatelessWidget {
  final List entries;

  const _AreaTrendTable({required this.entries});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: kLifeAreas.map((config) {
          final scores = entries.map((e) {
            try {
              return e.areas
                  .firstWhere((a) => a.areaId == config.id)
                  .score as double;
            } catch (_) {
              return 5.0;
            }
          }).toList();

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(config.icon, color: config.color, size: 16),
                const SizedBox(width: 8),
                SizedBox(
                  width: 90,
                  child: Text(
                    config.name,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: Row(
                    children: scores.map((s) {
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          height: 20,
                          decoration: BoxDecoration(
                            color: config.color.withValues(alpha: (s / 10) * 0.8 + 0.1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            s.toInt().toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
