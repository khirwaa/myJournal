import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/life_area.dart';

class WheelOfLifeChart extends StatefulWidget {
  final List<LifeAreaEntry> areas;
  final double size;

  const WheelOfLifeChart({super.key, required this.areas, this.size = 220});

  @override
  State<WheelOfLifeChart> createState() => _WheelOfLifeChartState();
}

class _WheelOfLifeChartState extends State<WheelOfLifeChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: widget.size * 0.2,
          pieTouchData: PieTouchData(
            touchCallback: (event, response) {
              setState(() {
                _touched = response?.touchedSection?.touchedSectionIndex ?? -1;
              });
            },
          ),
          sections: List.generate(widget.areas.length, (i) {
            final area = widget.areas[i];
            final config = kLifeAreas.firstWhere(
              (c) => c.id == area.areaId,
              orElse: () => kLifeAreas[i % kLifeAreas.length],
            );
            final isTouched = i == _touched;
            final radius = isTouched ? widget.size * 0.32 : widget.size * 0.28;
            return PieChartSectionData(
              color: config.color.withValues(alpha: isTouched ? 1.0 : 0.85),
              value: area.score.clamp(1.0, 10.0),
              title: isTouched ? '${area.score.toStringAsFixed(1)}\n${config.name}' : '',
              radius: radius,
              titleStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              badgeWidget: isTouched
                  ? null
                  : _AreaIcon(icon: config.icon, color: config.color),
              badgePositionPercentageOffset: 0.85,
            );
          }),
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ),
    );
  }
}

class _AreaIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _AreaIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 11, color: Colors.white),
    );
  }
}
