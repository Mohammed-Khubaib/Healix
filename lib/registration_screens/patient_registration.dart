// lib/registration_screens/patient_registration.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';

class PatientRegistrationScreen extends StatefulWidget {
  final int clinicId;
  final int? patientId;

  const PatientRegistrationScreen({
    super.key,
    required this.clinicId,
    this.patientId,
  });

  @override
  State<PatientRegistrationScreen> createState() =>
      _PatientRegistrationScreenState();
}

class _PatientRegistrationScreenState extends State<PatientRegistrationScreen> {
  // General Info
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  String? _gender = 'male';

  // Contact Info
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Note (kept for general remarks)
  final TextEditingController _noteController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.patientId != null) {
      _loadPatient();
    }
  }

  Future<void> _savePatient() async {
    // Validation
    final name = _nameController.text.trim();
    final ageStr = _ageController.text.trim();
    if (name.isEmpty || ageStr.isEmpty || _gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill name, age, and gender')),
      );
      return;
    }

    final age = int.tryParse(ageStr);
    if (age == null || age < 0 || age > 120) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a valid age')));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final contactInfo = {
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
      };

      // Provide minimal valid defaults for unused fields
      // final emptyVisits = jsonEncode([]);
      // final emptyAccount = jsonEncode({
      //   'total_charges': 0,
      //   'paid_full': true,
      //   'amount_paid': 0,
      // });
      // final emptyPrescription = jsonEncode([]);

      final db = await DatabaseServices.instance.database;
      final patientData = {
        'clinic_id': widget.clinicId,
        'name': name,
        'age': age,
        'gender': _gender == 'male' ? 'Male' : 'Female',
        'contact_info': jsonEncode(contactInfo),
        'note': _noteController.text.trim(), // can be null/empty
      };

      if (widget.patientId != null) {
        await db.update(
          'patients',
          patientData,
          where: 'id = ?',
          whereArgs: [widget.patientId],
        );
      } else {
        await db.insert('patients', patientData);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.patientId != null ? 'Patient updated!' : 'Patient added!',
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
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadPatient() async {
    final db = await DatabaseServices.instance.database;
    final result = await db.query(
      'patients',
      where: 'id = ?',
      whereArgs: [widget.patientId],
    );
    if (result.isEmpty) return;

    final patient = result.first;
    final contactInfo =
        jsonDecode(patient['contact_info'].toString()) as Map<String, dynamic>;

    setState(() {
      _nameController.text = patient['name'].toString();
      _ageController.text = patient['age'].toString();
      _gender = patient['gender'] == 'Male' ? 'male' : 'female';
      _addressController.text = contactInfo['address'] ?? '';
      _phoneController.text = contactInfo['phone'] ?? '';
      _emailController.text = contactInfo['email'] ?? '';
      _noteController.text = patient['note']?.toString() ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6E8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
          ),
        ),
        actions: [
          if (widget.patientId != null)
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Delete Patient"),
                    content: const Text(
                      "Are you sure you want to delete this patient?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          final db = await DatabaseServices.instance.database;
                          await db.delete(
                            'patients',
                            where: 'id = ?',
                            whereArgs: [widget.patientId],
                          );
                          Navigator.pop(context, true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Patient deleted')),
                          );
                        },
                        child: const Text("Delete"),
                      ),
                    ],
                  ),
                );
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Clrs.lightRed,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Clrs.red),
                ),
                child: const Icon(Icons.delete, color: Clrs.red, size: 24),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  widget.patientId != null ? 'Edit Patient' : 'Add Patient',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Clrs.black,
                  ),
                ),
                const SizedBox(height: 24),

                // ===== GENERAL INFORMATION =====
                const Text(
                  'General Information',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ageController,
                        decoration: InputDecoration(
                          labelText: 'Age',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    ..._buildGenderButtons(),
                  ],
                ),
                const SizedBox(height: 24),

                // ===== CONTACT INFORMATION =====
                const Text(
                  'Contact Information',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _addressController,
                  decoration: InputDecoration(
                    labelText: 'Address/Location',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 24),

                // ===== NOTE (Optional) =====
                const Text(
                  'Note',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    labelText: 'Add a short note',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                // Save Button
                Center(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _savePatient,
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
                    child: const Text(
                      'Save',
                      style: TextStyle(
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
      ),
    );
  }

  List<Widget> _buildGenderButtons() {
    return [
      GestureDetector(
        onTap: () => setState(() => _gender = 'male'),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _gender == 'male' ? Clrs.lightBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _gender == 'male' ? Clrs.blue : Clrs.grey,
            ),
          ),
          child: const Icon(Icons.male, color: Clrs.blue, size: 24),
        ),
      ),
      const SizedBox(width: 8),
      GestureDetector(
        onTap: () => setState(() => _gender = 'female'),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _gender == 'female' ? Clrs.lightRed : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _gender == 'female' ? Clrs.pink : Clrs.grey,
            ),
          ),
          child: const Icon(Icons.female, color: Clrs.pink, size: 24),
        ),
      ),
    ];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
