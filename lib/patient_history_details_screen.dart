// lib/patient_history_details_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';

class PatientHistoryDetailsScreen extends StatefulWidget {
  final int patientId;
  final int clinicId;

  const PatientHistoryDetailsScreen({
    super.key,
    required this.patientId,
    required this.clinicId,
  });

  @override
  State<PatientHistoryDetailsScreen> createState() =>
      _PatientHistoryDetailsScreenState();
}

class _PatientHistoryDetailsScreenState
    extends State<PatientHistoryDetailsScreen> {
  List<Map<String, dynamic>> _appointments = [];
  Map<int, Map<String, dynamic>> _visitsMap = {};
  Map<String, dynamic>? _patient;
  bool _isLoading = true;
  int _totalAppointments = 0;
  double _totalCharges = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final db = await DatabaseServices.instance.database;

      // Load patient
      final patientResult = await db.query(
        'patients',
        where: 'id = ?',
        whereArgs: [widget.patientId],
      );
      final patient = patientResult.isNotEmpty ? patientResult.first : null;

      // Load appointments
      final appts = await db.query(
        'appointments',
        where: 'clinic_id = ? AND patient_id = ?',
        whereArgs: [widget.clinicId, widget.patientId],
        orderBy: 'datetime DESC',
      );

      Map<int, Map<String, dynamic>> visitsMap = {};
      double totalCharges = 0.0;
      if (appts.isNotEmpty) {
        final apptIds = appts.map((a) => a['id'] as int).toList();
        final visits = await db.query(
          'visits',
          where: 'appointment_id IN (${apptIds.join(',')})',
        );
        for (var v in visits) {
          visitsMap[v['appointment_id'] as int] = v;
          totalCharges += (v['total_charges'] as double?) ?? 0.0;
        }
      }

      if (!mounted) return;
      setState(() {
        _patient = patient;
        _appointments = appts;
        _visitsMap = visitsMap;
        _totalAppointments = appts.length;
        _totalCharges = totalCharges;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading history: $e')));
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_patient?['name'] ?? 'Patient History')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        // 🔢 Summary Card
        _buildSummaryCard(),
        const SizedBox(height: 16),
        // 📅 Appointments List
        Expanded(
          child: _appointments.isEmpty
              ? const Center(child: Text('No appointments found'))
              : _buildAppointmentList(),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatItem(
              value: '$_totalAppointments',
              label: 'Appointments',
              icon: Icons.event,
            ),
            Container(width: 1, height: 40, color: Colors.grey.shade300),
            _buildStatItem(
              value: '\$${_totalCharges.toStringAsFixed(2)}',
              label: 'Total Paid',
              icon: Icons.attach_money,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required IconData icon,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 24, color: Clrs.green),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildAppointmentList() {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (var appt in _appointments) {
      final dateStr = DateTime.parse(
        appt['datetime'],
      ).toIso8601String().split('T')[0];
      grouped.putIfAbsent(dateStr, () => []).add(appt);
    }

    return ListView.builder(
      itemCount: grouped.length,
      itemBuilder: (context, index) {
        final dateKey = grouped.keys.elementAt(index);
        final apptsForDate = grouped[dateKey]!;
        final date = DateTime.parse(dateKey);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                '${date.day} ${_monthName(date.month)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
            ...apptsForDate.map((appt) {
              final visit = _visitsMap[appt['id'] as int];
              return _buildAppointmentCard(appt, visit);
            }).toList(),
          ],
        );
      },
    );
  }

  Widget _buildAppointmentCard(
    Map<String, dynamic> appt,
    Map<String, dynamic>? visit,
  ) {
    final status = appt['status'] as String?;
    final statusColor = _getStatusColor(status);
    final medicines = visit != null && visit['medicines'] != null
        ? List<String>.from(jsonDecode(visit['medicines']))
        : [];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formatDateTime(appt['datetime']),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    status?.toUpperCase() ?? 'SCHEDULED',
                    style: TextStyle(color: statusColor, fontSize: 12),
                  ),
                ),
              ],
            ),
            if (appt['purpose'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Purpose: ${appt['purpose']}'),
              ),
            if (visit != null) ...[
              const Divider(height: 16),
              const Text(
                'Visit Summary',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              if (medicines.isNotEmpty) ...[
                const SizedBox(height: 4),
                const Text('Medicines:'),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: medicines.map((med) {
                    return Chip(
                      label: Text(med),
                      backgroundColor: Clrs.lightGreen,
                    );
                  }).toList(),
                ),
              ],
              if (visit['total_charges'] != null &&
                  visit['total_charges'] != 0) ...[
                const SizedBox(height: 6),
                Text('Charges: \$${visit['total_charges']}'),
              ],
              if (visit['note'] != null) ...[
                const SizedBox(height: 6),
                Text('Note: ${visit['note']}'),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  String _formatDateTime(String datetimeStr) {
    final dt = DateTime.parse(datetimeStr);
    return '${dt.day}/${dt.month}/${dt.year} ${_formatTime(datetimeStr)}';
  }

  String _formatTime(String datetimeStr) {
    final dateTime = DateTime.parse(datetimeStr);
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    return '${hour % 12 == 0 ? 12 : hour % 12}:${minute.toString().padLeft(2, '0')} ${hour >= 12 ? 'PM' : 'AM'}';
  }

  String _monthName(int month) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
