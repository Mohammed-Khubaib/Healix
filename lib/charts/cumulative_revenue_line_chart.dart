// lib/charts/cumulative_revenue_line_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:healix/configs/themes/colors.dart';

class CumulativeRevenueLineChart extends StatefulWidget {
  final List<Map<String, dynamic>> data;

  const CumulativeRevenueLineChart({super.key, required this.data});

  @override
  State<CumulativeRevenueLineChart> createState() =>
      _CumulativeRevenueLineChartState();
}

class _CumulativeRevenueLineChartState
    extends State<CumulativeRevenueLineChart> {
  // Use your brand colors for gradient
  final List<Color> _gradientColors = [Clrs.lightGreen, Clrs.green];

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const Center(child: Text('No revenue data'));
    }

    return AspectRatio(
      aspectRatio: 1.7,
      child: Padding(
        padding: const EdgeInsets.only(
          right: 18,
          left: 12,
          top: 24,
          bottom: 12,
        ),
        child: LineChart(_mainData()),
      ),
    );
  }

  LineChartData _mainData() {
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) {
          return FlLine(color: Clrs.defaultAppIconGrey, strokeWidth: 0.8);
        },
        // getDrawingVerticalLine: (value) {
        //   return FlLine(color: Clrs.defaultAppIconGrey, strokeWidth: 0.8);
        // },
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: _getXAxisInterval(widget.data.length),
            getTitlesWidget: (value, meta) {
              if (value.toInt() >= widget.data.length) {
                return const SizedBox();
              }
              final date = widget.data[value.toInt()]['day'] as String;
              final day = date.split('-').last;
              return Text(
                day,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Clrs.black,
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 42,
            interval: _getYAxisInterval(_getMaxY()),
            getTitlesWidget: (value, meta) {
              return Text(
                '\$${value.toInt()}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Clrs.black,
                ),
                textAlign: TextAlign.left,
              );
            },
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      // 👇 ONLY LEFT + BOTTOM BORDERS
      borderData: FlBorderData(
        show: true,
        border: Border(
          bottom: BorderSide(color: Clrs.black, width: 1.2),
          left: BorderSide(color: Clrs.black, width: 1.2),
          top: BorderSide.none,
          right: BorderSide.none,
        ),
      ),
      minX: 0,
      maxX: (widget.data.length - 1).toDouble(),
      minY: 0,
      maxY: _getMaxY(),
      lineBarsData: [
        LineChartBarData(
          spots: widget.data.asMap().entries.map((entry) {
            return FlSpot(
              entry.key.toDouble(),
              (entry.value['cumulative'] as double),
            );
          }).toList(),
          isCurved: true,
          gradient: LinearGradient(colors: _gradientColors),
          barWidth: 4,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: _gradientColors
                  .map((color) => color.withOpacity(0.3))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  double _getXAxisInterval(int dataLength) {
    if (dataLength <= 7) return 1;
    if (dataLength <= 15) return 2;
    if (dataLength <= 30) return 5;
    return 7;
  }

  double _getMaxY() {
    if (widget.data.isEmpty) return 10;
    final actualMax = widget.data.last['cumulative'] as double;
    if (actualMax == 0) return 10;

    final interval = _getYAxisIntervalForValue(actualMax);
    // Round up to nearest multiple of interval
    final maxY = (actualMax / interval).ceil() * interval;
    return maxY.toDouble();
  }

  // Helper: get interval based on value
  double _getYAxisIntervalForValue(double value) {
    if (value <= 10) return 2;
    if (value <= 50) return 10;
    if (value <= 100) return 20;
    return 50;
  }

  // Updated: now based on actual data max, not maxY
  double _getYAxisInterval(double dummy) {
    if (widget.data.isEmpty) return 2;
    final actualMax = widget.data.last['cumulative'] as double;
    return _getYAxisIntervalForValue(actualMax);
  }
}
