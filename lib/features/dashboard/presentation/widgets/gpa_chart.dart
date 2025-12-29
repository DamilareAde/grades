import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../data/models/semester_model.dart';
import '../../domain/logic/gpa_calculator.dart';

class GpaChart extends StatelessWidget {
  final List<SemesterModel> semesters;

  const GpaChart({super.key, required this.semesters});

  @override
  Widget build(BuildContext context) {
    // 1. Prepare Data: Calculate GPA for each semester
    // We reverse the list because we want 100L -> 400L (Oldest -> Newest)
    final sortedSemesters = semesters.reversed.toList();

    List<FlSpot> spots = [];

    for (int i = 0; i < sortedSemesters.length; i++) {
      final gpa = GpaCalculator.calculate(sortedSemesters[i].courses.toList());
      spots.add(FlSpot(i.toDouble(), gpa));
    }

    if (spots.isEmpty) return const SizedBox();

    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.only(right: 20, top: 20, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            // Hide Top and Right labels
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            // Bottom Labels (Semester Names)
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < sortedSemesters.length) {
                    // Show only the first letter of semester name to save space
                    // e.g. "400L Alpha" -> "4..."
                    return Text(
                      (index + 1).toString(),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (sortedSemesters.length - 1).toDouble(),
          minY: 0,
          maxY: 5,
          // The Line styling
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.blue.shade800,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blue.withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
