// lib/charts/daily_appointments_bar_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:healix/configs/themes/colors.dart';

class DailyAppointmentsBarChart extends StatefulWidget {
  final List<Map<String, dynamic>> data;

  const DailyAppointmentsBarChart({super.key, required this.data});

  @override
  State<DailyAppointmentsBarChart> createState() =>
      _DailyAppointmentsBarChartState();
}

class _DailyAppointmentsBarChartState extends State<DailyAppointmentsBarChart> {
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const Center(child: Text('No appointment data'));
    }

    return AspectRatio(
      aspectRatio: 1.4,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _calculateMaxY(widget.data),
          barTouchData: BarTouchData(
            touchCallback: (FlTouchEvent event, barTouchResponse) {
              setState(() {
                if (!event.isInterestedForInteractions ||
                    barTouchResponse == null ||
                    barTouchResponse.spot == null) {
                  touchedIndex = null;
                  return;
                }
                touchedIndex = barTouchResponse.spot!.touchedBarGroupIndex;
              });
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= widget.data.length) {
                    return const SizedBox();
                  }
                  final day = widget.data[value.toInt()]['day'] as String;
                  final dayNumber = day.split('-').last;
                  return Text(
                    dayNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.black,
                    ),
                  );
                },
                interval: 1,
                reservedSize: 24, // space for labels
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 12, // space for Y-axis numbers
                maxIncluded: false,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
                interval: 1,
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false, // only horizontal grid lines
            getDrawingHorizontalLine: (value) {
              return FlLine(color: Colors.grey.shade300, strokeWidth: 0.5);
            },
          ),
          borderData: FlBorderData(
            show: true,
            border: Border(
              bottom: BorderSide(color: Colors.black, width: 1.2),
              // top: BorderSide(color: Colors.black, width: 1.2),
              left: BorderSide(color: Colors.black, width: 1.2),
              right: BorderSide(
                color: Colors.transparent,
                width: 0,
              ), // open right
            ),
          ),
          barGroups: widget.data.asMap().entries.map((entry) {
            final index = entry.key;
            final day = entry.value;
            return _buildBarGroup(
              x: index,
              scheduled: day['scheduled'] as int,
              completed: day['completed'] as int,
              cancelled: day['cancelled'] as int,
              isTouched: touchedIndex == index,
            );
          }).toList(),
        ),
      ),
    );
  }

  double _calculateMaxY(List<Map<String, dynamic>> data) {
    double max = 0;
    for (final day in data) {
      final total =
          (day['scheduled'] as int) +
          (day['completed'] as int) +
          (day['cancelled'] as int);
      if (total > max) max = total.toDouble();
    }
    return max == 0 ? 1 : max * 1.2;
  }

  // Auto-adjust Y-axis interval based on max value
  double _getYAxisInterval(double maxY) {
    if (maxY <= 5) return 1;
    if (maxY <= 10) return 2;
    if (maxY <= 20) return 5;
    return 10;
  }

  BarChartGroupData _buildBarGroup({
    required int x,
    required int scheduled,
    required int completed,
    required int cancelled,
    required bool isTouched,
  }) {
    final barWidth = isTouched ? 24.0 : 16.0;
    final total = scheduled + completed + cancelled;

    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: total.toDouble(),
          width: barWidth,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
          rodStackItems: [
            BarChartRodStackItem(0, scheduled.toDouble(), Clrs.blue),
            BarChartRodStackItem(
              scheduled.toDouble(),
              (scheduled + completed).toDouble(),
              Clrs.green,
            ),
            BarChartRodStackItem(
              (scheduled + completed).toDouble(),
              total.toDouble(),
              Clrs.red,
            ),
          ],
          borderSide: isTouched
              ? const BorderSide(color: Colors.black, width: 2)
              : BorderSide.none,
        ),
      ],
    );
  }
}
