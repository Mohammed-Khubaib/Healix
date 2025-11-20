// lib/registration_screens/assistant_registration.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/settings/constants/constants.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';

class AssistantRegistrationScreen extends StatefulWidget {
  final int clinicId;
  final int? assistantId; // 👈 Renamed (was doctorId)

  const AssistantRegistrationScreen({
    super.key,
    required this.clinicId,
    this.assistantId, // 👈
  });

  @override
  State<AssistantRegistrationScreen> createState() =>
      _AssistantRegistrationScreenState();
}

class _AssistantRegistrationScreenState
    extends State<AssistantRegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _gender;
  List<String> _qualifications = [];
  List<TextEditingController> _qualificationControllers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.assistantId != null) {
      // 👈
      _loadAssistant(); // 👈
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

  Future<void> _saveAssistant() async {
    // 👈 Renamed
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
      final assistantData = {
        // 👈
        'clinic_id': widget.clinicId,
        'name': name,
        'age': age,
        'gender': _gender == 'male' ? 'Male' : 'Female',
        'qualifications': jsonEncode(qualifications),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
      };

      if (widget.assistantId != null) {
        // 👈
        await db.update(
          'assistants', // 👈 Correct table name
          assistantData,
          where: 'id = ?',
          whereArgs: [widget.assistantId], // 👈
        );
      } else {
        await db.insert('assistants', assistantData); // 👈
      }

      Navigator.pop(context, true);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.assistantId !=
                    null // 👈
                ? 'Assistant updated successfully!'
                : 'Assistant added successfully!',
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

  Future<void> _loadAssistant() async {
    // 👈 Renamed
    final db = await DatabaseServices.instance.database;
    final result = await db.query(
      'assistants', // 👈 Correct table
      where: 'id = ?',
      whereArgs: [widget.assistantId], // 👈
    );

    if (result.isEmpty) return;

    final assistant = result.first; // 👈
    final List<String> loadedQualifications = List<String>.from(
      jsonDecode(assistant['qualifications'].toString()),
    );

    setState(() {
      _nameController.text = assistant['name'].toString();
      _ageController.text = assistant['age'].toString();
      _gender = assistant['gender'] == 'Male' ? 'male' : 'female';
      _emailController.text = assistant['email'].toString() ?? '';
      _phoneController.text = assistant['phone'].toString() ?? '';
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
          if (widget.assistantId != null) // 👈
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Delete Assistant"), // 👈
                    content: const Text(
                      "Are you sure you want to delete this assistant?", // 👈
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
                            'assistants', // 👈
                            where: 'id = ?',
                            whereArgs: [widget.assistantId], // 👈
                          );
                          Navigator.pop(context, true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Assistant deleted'),
                            ), // 👈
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
                // Title
                if (widget.assistantId != null) // 👈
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
                          text: 'Assistant', // 👈
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.pink[700], // 👈 Use pink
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
                          text: 'Add an ', // 👈 "an" for Assistant
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Clrs.black,
                          ),
                        ),
                        TextSpan(
                          text: 'Assistant', // 👈
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.pink[700], // 👈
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
                // Save Button (unchanged)
                Center(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveAssistant, // 👈
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Clrs.lightPink, // 👈 Use pink
                      foregroundColor: Clrs.pink,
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
                        color: Clrs.pink,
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
