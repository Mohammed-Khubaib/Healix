// lib/select_patient_screen.dart
import 'package:flutter/material.dart';
import 'package:healix/services/database_services.dart';

class SelectPatientScreen extends StatefulWidget {
  final int clinicId;

  const SelectPatientScreen({super.key, required this.clinicId});

  @override
  State<SelectPatientScreen> createState() => _SelectPatientScreenState();
}

class _SelectPatientScreenState extends State<SelectPatientScreen> {
  List<Map<String, dynamic>> _patients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    final db = await DatabaseServices.instance.database;
    final result = await db.query(
      'patients',
      where: 'clinic_id = ?',
      whereArgs: [widget.clinicId],
      orderBy: 'name ASC',
    );

    setState(() {
      _patients = result;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Patient')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _patients.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No patients found.'),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _patients.length,
              itemBuilder: (context, index) {
                final patient = _patients[index];
                return ListTile(
                  leading: Icon(
                    patient['gender'] == 'Male' ? Icons.male : Icons.female,
                    color: patient['gender'] == 'Male'
                        ? Colors.blue
                        : Colors.pink,
                  ),
                  title: Text(patient['name']),
                  subtitle: Text('${patient['gender']} | ${patient['age']}'),
                  onTap: () => Navigator.pop(context, patient),
                );
              },
            ),
    );
  }
}
