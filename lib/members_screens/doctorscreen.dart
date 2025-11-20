import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart'; // For SVG icon
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';
import 'package:healix/registration_screens/doctor_registration.dart'; // Add this
import 'dart:convert'; // For JSON decoding

class DoctorScreen extends StatefulWidget {
  final int clinicId; // 👈 Pass clinic ID from Home screen

  const DoctorScreen({super.key, required this.clinicId});

  @override
  State<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends State<DoctorScreen> {
  List<Map<String, dynamic>> _doctors = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    try {
      final db = await DatabaseServices.instance.database;
      final doctors = await db.query(
        'doctors',
        where: 'clinic_id = ?',
        whereArgs: [widget.clinicId],
      );

      if (mounted) {
        setState(() {
          _doctors = doctors;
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
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back),
        //   onPressed: () => Navigator.pop(context),
        // ),
        title: Text(
          'Doctors',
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
                  DoctorRegistrationScreen(clinicId: widget.clinicId),
            ),
          );
          if (result == true) {
            // 👇 Reload doctors after adding new one
            _loadDoctors();
          }
        },
        child: const Icon(Icons.add_rounded, size: 30),
        backgroundColor: Clrs.white,
        foregroundColor: Clrs.yellow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Clrs.yellow, width: 2),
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
            TextButton(onPressed: _loadDoctors, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_doctors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/doctor.svg', // 👈 Use your doctor SVG
              width: 150,
              height: 150,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            Text(
              'No Doctors Added Yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            // TextButton(
            //   onPressed: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //         builder: (context) => const DoctorRegistrationScreen(),
            //       ),
            //     );
            //   },
            //   child: const Text('Add First Doctor'),
            // ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // 👇 Top SVG Icon
          SvgPicture.asset(
            'assets/icons/doctor.svg', // Replace with your actual path
            width: 150,
            height: 150,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 24),

          // 👇 Title
          Text(
            'Doctors of Clinic',
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Clrs.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // 👇 Doctor List
          Expanded(
            child: ListView.builder(
              itemCount: _doctors.length,
              itemBuilder: (context, index) {
                final doctor = _doctors[index];
                final name = doctor['name'] as String;
                final qualificationsJson = doctor['qualifications'] as String;
                final qualifications =
                    jsonDecode(qualificationsJson) as List<dynamic>;
                final firstQualification = qualifications.isNotEmpty
                    ? qualifications[0]
                    : 'No Qualifications';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Clrs.lightYellow, // Light yellow background
                    border: Border.all(
                      color: Clrs.yellow,
                      width: 2,
                    ), // Yellow border
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: SvgPicture.asset(
                      'assets/icons/doctor.svg', // Small icon on left
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                    ),
                    title: Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Clrs.yellow,
                      ),
                    ),
                    subtitle: Text(
                      firstQualification,
                      style: TextStyle(fontSize: 14, color: Clrs.yellow),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Clrs.yellow,
                    ),
                    onTap: () {
                      // TODO: Navigate to doctor details screen later
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DoctorRegistrationScreen(
                            clinicId: widget.clinicId,
                            doctorId: doctor['id'] as int,
                          ),
                        ),
                      );
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Viewing $name')));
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
