// lib/members_screens/patient_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';
import 'package:healix/registration_screens/patient_registration.dart';
import 'dart:convert';

class PatientScreen extends StatefulWidget {
  final int clinicId;
  const PatientScreen({super.key, required this.clinicId});

  @override
  State<PatientScreen> createState() => _PatientScreenState();
}

class _PatientScreenState extends State<PatientScreen> {
  List<Map<String, dynamic>> _patients = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    try {
      final db = await DatabaseServices.instance.database;
      final patients = await db.query(
        'patients',
        where: 'clinic_id = ?',
        whereArgs: [widget.clinicId],
      );

      if (mounted) {
        setState(() {
          _patients = patients;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Patients',
          style: textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Clrs.black,
          ),
        ),
        centerTitle: true,
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  PatientRegistrationScreen(clinicId: widget.clinicId),
            ),
          );
          if (result == true) {
            _loadPatients();
          }
        },
        child: const Icon(Icons.add_rounded, size: 30),
        backgroundColor: Clrs.white,
        foregroundColor: Clrs.green,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Clrs.green, width: 2),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildBody() {
    final textTheme = Theme.of(context).textTheme;
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Error: $_error', textAlign: TextAlign.center),
            TextButton(onPressed: _loadPatients, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_patients.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/patient.svg',
              width: 150,
              height: 150,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            Text(
              'No Patients Added Yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          SvgPicture.asset(
            'assets/icons/patient.svg',
            width: 150,
            height: 150,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 24),
          Text(
            'Patients of Clinic',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Clrs.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: _patients.length,
              itemBuilder: (context, index) {
                final patient = _patients[index];
                final name = patient['name'] as String;
                final contactInfo =
                    jsonDecode(patient['contact_info']) as Map<String, dynamic>;
                final phone = contactInfo['phone'] ?? 'No phone';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Clrs.lightGreen,
                    border: Border.all(color: Clrs.green, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: SvgPicture.asset(
                      'assets/icons/patient.svg',
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                    ),
                    title: Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Clrs.green,
                      ),
                    ),
                    subtitle: Text(
                      phone,
                      style: TextStyle(fontSize: 14, color: Clrs.green),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Clrs.green,
                    ),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PatientRegistrationScreen(
                            clinicId: widget.clinicId,
                            patientId: patient['id'] as int,
                          ),
                        ),
                      );
                      if (result == true) {
                        _loadPatients();
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
