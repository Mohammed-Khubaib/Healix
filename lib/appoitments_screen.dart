// lib/appoitments_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/registration_screens/appointment_registration_screen.dart';
import 'package:healix/registration_screens/patient_registration.dart';
import 'package:healix/select_patient_screen.dart';
import 'package:healix/services/database_services.dart';
import 'package:healix/visit_details_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  final int clinicId;

  const AppointmentsScreen({super.key, required this.clinicId});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Map<String, dynamic>> _appointments = [];
  Map<int, Map<String, dynamic>> _patientsMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final db = await DatabaseServices.instance.database;

      final appts = await db.query(
        'appointments',
        where: 'clinic_id = ?',
        whereArgs: [widget.clinicId],
        orderBy: 'datetime DESC',
      );

      final patients = await db.query(
        'patients',
        where: 'clinic_id = ?',
        whereArgs: [widget.clinicId],
      );

      final patientMap = <int, Map<String, dynamic>>{};
      for (var p in patients) {
        patientMap[p['id'] as int] = p;
      }

      setState(() {
        _appointments = appts;
        _patientsMap = patientMap;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading  $e')));
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelAppointment(int appointmentId) async {
    try {
      final db = await DatabaseServices.instance.database;
      await db.update(
        'appointments',
        {'status': 'cancelled'},
        where: 'id = ?',
        whereArgs: [appointmentId],
      );
      _loadData();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Appointment cancelled')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _addAppointment() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Is this for a new or existing patient?',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, 'new'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Clrs.lightGreen,
                      foregroundColor: Clrs.green,
                    ),
                    child: const Text('New Patient'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, 'existing'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Clrs.lightBlue,
                      foregroundColor: Clrs.blue,
                    ),
                    child: const Text('Existing Patient'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (selected == 'new') {
      final patientAdded = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PatientRegistrationScreen(clinicId: widget.clinicId),
        ),
      );
      if (patientAdded == true) {
        _loadData();
      }
    } else if (selected == 'existing') {
      final patient = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SelectPatientScreen(clinicId: widget.clinicId),
        ),
      );
      if (patient != null) {
        // I want to change this now/ i want to add the visit details instead of registration editing!
        final appointmentCreated = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AppointmentRegistrationScreen(
              clinicId: widget.clinicId,
              patient: patient,
            ),
          ),
        );
        if (appointmentCreated == true) {
          _loadData();
        }
      }
    }
  }

  // ✅ DELETE APPOINTMENT HELPER
  Future<void> _deleteAppointment(int appointmentId) async {
    try {
      final db = await DatabaseServices.instance.database;
      await db.delete(
        'appointments',
        where: 'id = ?',
        whereArgs: [appointmentId],
      );
      _loadData(); // Refresh
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Appointment deleted')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  // ✅ EDIT APPOINTMENT HELPER
  Future<void> _editAppointment(Map<String, dynamic> appt) async {
    final patient = _patientsMap[appt['patient_id'] as int];
    if (patient == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AppointmentRegistrationScreen(
          clinicId: widget.clinicId,
          appointmentId: appt['id'] as int,
        ),
      ),
    );
    if (result == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            width: 24,
            height: 24,
            child: SvgPicture.asset(
              'assets/icons/app_logo_2.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          'Healix',
          style: textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Clrs.black,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _appointments.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_available, size: 64, color: Clrs.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No appointments yet.',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap + to schedule one!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : _buildAppointmentList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _addAppointment,
        child: const Icon(Icons.add),
      ),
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
        final appointmentsForDate = grouped[dateKey]!;
        final date = DateTime.parse(dateKey);
        final textTheme = Theme.of(context).textTheme;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${date.day} ${date.monthName}',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Clrs.grey,
                ),
              ),
              const SizedBox(height: 8),
              ...appointmentsForDate
                  .asMap()
                  .entries
                  .map(
                    (entry) => _buildAppointmentCard(
                      appt: entry.value,
                      stableIndex: entry.key,
                    ),
                  )
                  .toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppointmentCard({
    required Map<String, dynamic> appt,

    required int stableIndex,
  }) {
    final patient = _patientsMap[appt['patient_id'] as int];
    final textTheme = Theme.of(context).textTheme;
    final isEditable = appt['status'] == 'scheduled';
    // Build the actual card content
    final cardContent = Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 5),
      child: _buildCardContent(appt, patient, stableIndex, textTheme),
    );

    // For DELETED patients: only delete action
    if (patient == null) {
      return Slidable(
        key: Key('appt_${appt['id']}'),
        endActionPane: isEditable
            ? ActionPane(
                motion: const ScrollMotion(),
                children: [
                  SlidableAction(
                    onPressed: (_) => _cancelAppointment(appt['id'] as int),
                    backgroundColor: Clrs.lightRed,
                    foregroundColor: Clrs.red,
                    icon: Icons.cancel,
                    label: 'Cancel',
                  ),
                  SlidableAction(
                    onPressed: (_) => _deleteAppointment(appt['id'] as int),
                    backgroundColor: Clrs.darkRed,
                    foregroundColor: Colors.white,
                    icon: Icons.delete,
                    label: 'Delete',
                  ),
                ],
              )
            : null,
        child: cardContent,
      );
    }

    // For EXISTING patients: edit + delete
    return Slidable(
      key: Key('appt_${appt['id']}'),
      startActionPane: isEditable
          ? ActionPane(
              motion: const ScrollMotion(),
              children: [
                SlidableAction(
                  onPressed: (_) => _editAppointment(appt),
                  backgroundColor: Clrs.lightBlue,
                  foregroundColor: Clrs.blue,
                  icon: Icons.edit,
                  label: 'Edit',
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
              ],
            )
          : null,
      endActionPane: isEditable
          ? ActionPane(
              motion: const ScrollMotion(),
              children: [
                SlidableAction(
                  onPressed: (_) => _cancelAppointment(appt['id'] as int),
                  backgroundColor: Clrs.lightRed,
                  foregroundColor: Clrs.red,
                  icon: Icons.cancel,
                  label: 'Cancel',
                ),
                SlidableAction(
                  onPressed: (_) => _deleteAppointment(appt['id'] as int),
                  backgroundColor: Clrs.darkRed,
                  foregroundColor: Colors.white,
                  icon: Icons.delete,
                  label: 'Delete',
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                ),
              ],
            )
          : null,
      child: cardContent,
    );
  }

  Widget _buildCardContent(
    Map<String, dynamic> appt,
    Map<String, dynamic>? patient,
    int stableIndex,
    TextTheme textTheme,
  ) {
    if (patient == null) {
      // DELETED PATIENT CARD
      return Card(
        margin: const EdgeInsets.only(bottom: 0),
        color: Clrs.lightRed,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Clrs.red, width: 2),
        ),
        child: ListTile(
          leading: SvgPicture.asset(
            'assets/icons/cross.svg',
            width: 40,
            height: 40,
            fit: BoxFit.contain,
            color: Clrs.red,
          ),
          title: Text(
            'Deleted Patient',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Clrs.red,
            ),
          ),
          subtitle: Text(
            'Appointment remains in schedule',
            style: textTheme.bodySmall?.copyWith(color: Clrs.red),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                _formatTime(appt['datetime']),
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Clrs.red,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // NORMAL PATIENT CARD
    final lightColors = [Clrs.lightGreen, Clrs.lightBlue, Clrs.lightYellow];
    final colors = [Clrs.green, Clrs.blue, Clrs.yellow];
    final colorIndex = stableIndex % colors.length;
    final bgColor = lightColors[colorIndex];
    final textColor = colors[colorIndex];

    return Card(
      margin: const EdgeInsets.only(bottom: 0),
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors[colorIndex], width: 2),
      ),
      child: ListTile(
        leading: SvgPicture.asset(
          'assets/icons/patient_2.svg',
          width: 40,
          height: 40,
          fit: BoxFit.contain,
          color: textColor,
        ),
        title: Text(
          patient['name'],
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        subtitle: Text(
          '${patient['gender']} • ${patient['age']} Yrs.',
          style: textTheme.bodySmall?.copyWith(color: textColor),
        ),
        trailing: Text(
          _formatTime(appt['datetime']),
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VisitDetailsScreen(
                appointmentId: appt['id'] as int, // ✅ 'appt' is available here!
                clinicId: widget.clinicId,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSwipeBackground(
    Map<String, dynamic> appt,
    Map<String, dynamic>? patient, {
    required bool isDelete,
  }) {
    final color = isDelete ? Clrs.lightRed : Clrs.lightBlue;
    final iconColor = isDelete ? Clrs.red : Clrs.blue;
    final label = isDelete ? 'Delete' : 'Edit';

    return Container(
      alignment: isDelete ? Alignment.centerRight : Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: color,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isDelete) Icon(Icons.edit, color: iconColor, size: 28),
          if (!isDelete) const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: iconColor,
              fontSize: 16,
            ),
          ),
          if (isDelete) const SizedBox(width: 12),
          if (isDelete) Icon(Icons.delete, color: iconColor, size: 28),
        ],
      ),
    );
  }

  String _formatTime(String datetimeStr) {
    final dateTime = DateTime.parse(datetimeStr);
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    return '${hour % 12 == 0 ? 12 : hour % 12}:${minute.toString().padLeft(2, '0')} ${hour >= 12 ? 'PM' : 'AM'}';
  }
}

extension DateExtensions on DateTime {
  String get monthName {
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
