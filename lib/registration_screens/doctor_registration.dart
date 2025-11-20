import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/settings/constants/constants.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';

class DoctorRegistrationScreen extends StatefulWidget {
  final int clinicId;
  final int? doctorId; // null = new doctor, non-null = edit mode
  const DoctorRegistrationScreen({
    super.key,
    required this.clinicId,
    this.doctorId,
  });

  @override
  State<DoctorRegistrationScreen> createState() =>
      _DoctorRegistrationScreenState();
}

class _DoctorRegistrationScreenState extends State<DoctorRegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _gender;
  List<String> _qualifications = [];
  List<TextEditingController> _qualificationControllers = [];
  bool _isLoading = false; // Removed _isLead

  @override
  void initState() {
    super.initState();
    if (widget.doctorId != null) {
      _loadDoctor();
    } else {
      _gender = 'male';
      _setQualifications(['']);
    }
  }

  void _setQualifications(List<String> qualifications) {
    _qualifications = qualifications;
    for (var controller in _qualificationControllers) {
      controller.dispose();
    }
    _qualificationControllers = qualifications
        .map((q) => TextEditingController(text: q))
        .toList();
  }

  Future<void> _saveDoctor() async {
    final name = _nameController.text.trim();
    final ageStr = _ageController.text.trim();
    if (name.isEmpty || ageStr.isEmpty || _gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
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

    final qualifications = _qualificationControllers
        .map((controller) => controller.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    if (qualifications.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one qualification')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final db = await DatabaseServices.instance.database;
      final doctorData = {
        'clinic_id': widget.clinicId,
        'name': name,
        'age': age,
        'gender': _gender == 'male' ? 'Male' : 'Female',
        'qualifications': jsonEncode(qualifications),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        // ⬇️ REMOVED is_lead
      };

      if (widget.doctorId != null) {
        await db.update(
          'doctors',
          doctorData,
          where: 'id = ?',
          whereArgs: [widget.doctorId],
        );
      } else {
        await db.insert('doctors', doctorData);
      }

      Navigator.pop(context, true); // 👈 Pass `true` to indicate data changed
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.doctorId != null
                ? 'Doctor updated successfully!'
                : 'Doctor added successfully!',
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

  Future<void> _loadDoctor() async {
    final db = await DatabaseServices.instance.database;
    final result = await db.query(
      'doctors',
      where: 'id = ?',
      whereArgs: [widget.doctorId],
    );

    if (result.isEmpty) return;

    final doctor = result.first;
    final List<String> loadedQualifications = List<String>.from(
      jsonDecode(doctor['qualifications'].toString()),
    );

    setState(() {
      _nameController.text = doctor['name'].toString();
      _ageController.text = doctor['age'].toString();
      _gender = doctor['gender'] == 'Male' ? 'male' : 'female';
      _emailController.text = doctor['email'].toString() ?? '';
      _phoneController.text = doctor['phone'].toString() ?? '';
      // ⬇️ REMOVED _isLead assignment
      _setQualifications(
        loadedQualifications.isEmpty ? [''] : loadedQualifications,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
          if (widget.doctorId != null)
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Delete Doctor"),
                    content: const Text(
                      "Are you sure you want to delete this doctor?",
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
                            'doctors',
                            where: 'id = ?',
                            whereArgs: [widget.doctorId],
                          );
                          Navigator.pop(
                            context,
                            true,
                          ); // 👈 Pass `true` to indicate data changed
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Doctor deleted')),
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
                child: SvgPicture.asset(delete, width: 24, height: 24),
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
                // Title (unchanged)
                if (widget.doctorId != null)
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Edit ',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Clrs.black,
                          ),
                        ),
                        TextSpan(
                          text: 'Doctor',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.yellow[700],
                          ),
                        ),
                        TextSpan(
                          text: ' Details',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Clrs.black,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Add a ',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Clrs.black,
                          ),
                        ),
                        TextSpan(
                          text: 'Doctor',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.yellow[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),

                // Name
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'Name',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Age + Gender
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ageController,
                        decoration: InputDecoration(
                          hintText: 'Age',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Male Button
                    GestureDetector(
                      onTap: () => setState(() => _gender = 'male'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _gender == 'male'
                              ? Clrs.lightBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _gender == 'male' ? Clrs.blue : Clrs.grey,
                          ),
                        ),
                        child: SvgPicture.asset(
                          male,
                          color: _gender == 'male' ? Clrs.blue : Clrs.grey,
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Female Button
                    GestureDetector(
                      onTap: () => setState(() => _gender = 'female'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _gender == 'female'
                              ? Clrs.lightRed
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: _gender == 'female'
                              ? Border.all(color: Clrs.pink)
                              : Border.all(color: Clrs.grey),
                        ),
                        child: SvgPicture.asset(
                          female,
                          width: 24,
                          height: 24,
                          color: _gender == 'female' ? Clrs.pink : Clrs.grey,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Qualifications
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _qualifications.length, // ✅
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _qualificationControllers[index],
                              // 🔸 Update the text field to read/write from _qualifications[index]
                              onChanged: (value) {
                                setState(() {
                                  _qualifications[index] = value;
                                });
                              },
                              // controller: TextEditingController(
                              //   text: _qualifications[index],
                              // ),
                              decoration: InputDecoration(
                                hintText: 'Qualification ${index + 1}',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey[300]!,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_qualifications.length > 1)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  final controller = _qualificationControllers
                                      .removeAt(index);
                                  controller.dispose();
                                  _qualifications.removeAt(index);
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Clrs.lightRed,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Clrs.red),
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: Clrs.red,
                                  size: 30,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),

                // Add Qualification Button
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _qualificationControllers.add(
                        TextEditingController(text: ''),
                      );
                      _qualifications.add('');
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.grey[600], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Add Qualification',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Email
                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    hintText: 'email',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Phone Number
                TextField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    hintText: 'Phone Number',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Save Button
                Center(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveDoctor,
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
                      'Save',
                      style: textTheme.bodyLarge?.copyWith(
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

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    for (var controller in _qualificationControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
