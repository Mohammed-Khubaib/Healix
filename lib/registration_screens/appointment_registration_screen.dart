import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart'; // 👈 Add this import
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';

class AppointmentRegistrationScreen extends StatefulWidget {
  final int clinicId;
  final Map<String, dynamic>? patient;
  final int? appointmentId;

  const AppointmentRegistrationScreen({
    super.key,
    required this.clinicId,
    this.patient,
    this.appointmentId,
  });

  @override
  State<AppointmentRegistrationScreen> createState() =>
      _AppointmentRegistrationScreenState();
}

class _AppointmentRegistrationScreenState
    extends State<AppointmentRegistrationScreen> {
  final TextEditingController _purposeController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime = TimeOfDay.now();

  bool _isLoading = false;
  Map<String, dynamic>? _loadedPatient;

  @override
  void initState() {
    super.initState();
    if (widget.appointmentId != null) {
      _loadAppointment();
    } else if (widget.patient != null) {
      _loadedPatient = widget.patient;
      _selectedDate = DateTime.now();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _loadAppointment() async {
    try {
      final db = await DatabaseServices.instance.database;

      final apptResult = await db.query(
        'appointments',
        where: 'id = ?',
        whereArgs: [widget.appointmentId],
      );
      if (apptResult.isEmpty) return;

      final appt = apptResult.first;
      _purposeController.text = appt['purpose']?.toString() ?? '';

      final apptDateTime = DateTime.parse(appt['datetime'].toString());
      _selectedDate = DateTime(
        apptDateTime.year,
        apptDateTime.month,
        apptDateTime.day,
      );
      _selectedTime = TimeOfDay(
        hour: apptDateTime.hour,
        minute: apptDateTime.minute,
      );

      final patientResult = await db.query(
        'patients',
        where: 'id = ?',
        whereArgs: [appt['patient_id']],
      );
      if (patientResult.isNotEmpty) {
        _loadedPatient = patientResult.first;
      }

      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading  $e')));
    }
  }

  Future<void> _deleteAppointment() async {
    if (widget.appointmentId == null) return;

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Appointment'),
        content: const Text(
          'Are you sure you want to delete this appointment?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final db = await DatabaseServices.instance.database;
        await db.delete(
          'appointments',
          where: 'id = ?',
          whereArgs: [widget.appointmentId],
        );

        if (!mounted) return;
        Navigator.pop(context, true); // Pop the screen AND signal refresh
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Appointment deleted'),
            backgroundColor: Colors.red,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting: $e')));
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _saveAppointment() async {
    if (_selectedDate == null ||
        _selectedTime == null ||
        _loadedPatient == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    setState(() => _isLoading = true);

    try {
      final db = await DatabaseServices.instance.database;
      final data = {
        'clinic_id': widget.clinicId,
        'patient_id': _loadedPatient!['id'],
        'doctor_id': null,
        'purpose': _purposeController.text.trim(),
        'datetime': dateTime.toIso8601String(),
        'status': 'scheduled',
      };

      if (widget.appointmentId != null) {
        // Update existing
        await db.update(
          'appointments',
          data,
          where: 'id = ?',
          whereArgs: [widget.appointmentId],
        );
      } else {
        // Insert new
        await db.insert('appointments', data);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.appointmentId != null
                ? 'Appointment updated!'
                : 'Appointment scheduled!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.appointmentId != null;
    final patientName = _loadedPatient?['name'] ?? 'Unknown Patient';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Appointment' : 'Schedule Appointment'),
        actions: [
          if (isEditing)
            IconButton(
              onPressed: _deleteAppointment,
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Clrs.lightRed,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Clrs.red),
                ),
                child: SvgPicture.asset(
                  'assets/icons/delete.svg', // 👈 Your SVG path
                  width: 24,
                  height: 24,
                  color: Clrs.red,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Patient Info Card
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.black, width: 1.0),
                  borderRadius: BorderRadius.circular(8), // optional
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      // SVG icon on the left
                      SvgPicture.asset(
                        'assets/icons/patient_2.svg', // make sure the path is correct
                        width: 40,
                        height: 40,
                        color: Clrs.black,
                      ),
                      const SizedBox(width: 16),
                      // Text on the right
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Patient: $patientName',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (_loadedPatient != null)
                            Text(
                              '${_loadedPatient!['gender']} • ${_loadedPatient!['age']} Yrs.',
                              style: const TextStyle(color: Colors.grey),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Purpose
              TextField(
                controller: _purposeController,
                decoration: InputDecoration(
                  labelText: 'Purpose of Visit (optional)',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Date & Time
              const Text(
                'Select Date & Time',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Date',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _selectedDate == null
                              ? 'Select Date'
                              : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectTime(context),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Time',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _selectedTime == null
                              ? 'Select Time'
                              : '${_selectedTime!.hour}:${_selectedTime!.minute.toString().padLeft(2, '0')} ${_selectedTime!.hour >= 12 ? 'PM' : 'AM'}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              // Save Button
              Center(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveAppointment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Clrs.lightGreen,
                    foregroundColor: Clrs.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                  child: Text(
                    isEditing ? 'Update Appointment' : 'Save Appointment',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Clrs.green,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
