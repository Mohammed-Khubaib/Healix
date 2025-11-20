// lib/charts/patient_type_pie_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:healix/configs/themes/colors.dart';

class PatientTypePieChart extends StatefulWidget {
  final int newPatients;
  final int returningPatients;

  const PatientTypePieChart({
    super.key,
    required this.newPatients,
    required this.returningPatients,
  });

  @override
  State<PatientTypePieChart> createState() => _PatientTypePieChartState();
}

class _PatientTypePieChartState extends State<PatientTypePieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.newPatients + widget.returningPatients;
    if (total == 0) {
      return const Center(child: Text('No patient data'));
    }

    return AspectRatio(
      aspectRatio: 1.3,
      child: Row(
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          touchedIndex = -1;
                          return;
                        }
                        touchedIndex = pieTouchResponse
                            .touchedSection!
                            .touchedSectionIndex;
                      });
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 50,
                  sections: _showingSections(total),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Legend
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLegendItem('New Patients', Clrs.green),
              const SizedBox(height: 8),
              _buildLegendItem('Returning Patients', Clrs.blue),
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  List<PieChartSectionData> _showingSections(int total) {
    return [
      _buildSection(
        index: 0,
        value: widget.newPatients,
        total: total,
        color: Clrs.green,
        isTouched: touchedIndex == 0,
      ),
      _buildSection(
        index: 1,
        value: widget.returningPatients,
        total: total,
        color: Clrs.blue,
        isTouched: touchedIndex == 1,
      ),
    ];
  }

  PieChartSectionData _buildSection({
    required int index,
    required int value,
    required int total,
    required Color color,
    required bool isTouched,
  }) {
    final fontSize = isTouched ? 20.0 : 14.0;
    final radius = isTouched ? 60.0 : 50.0;

    // Avoid division by zero
    final percentage = total > 0 ? (value / total * 100).toInt() : 0;
    final title = '$percentage%';

    return PieChartSectionData(
      color: color,
      value: value.toDouble(),
      title: title,
      radius: radius,
      titleStyle: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        shadows: const [Shadow(color: Colors.black54, blurRadius: 2)],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
