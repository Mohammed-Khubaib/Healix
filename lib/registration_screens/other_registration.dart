// lib/registration_screens/other_registration.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/settings/constants/constants.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';

class OtherRegistrationScreen extends StatefulWidget {
  final int clinicId;
  final int? otherId; // 👈 Renamed

  const OtherRegistrationScreen({
    super.key,
    required this.clinicId,
    this.otherId, // 👈
  });

  @override
  State<OtherRegistrationScreen> createState() =>
      _OtherRegistrationScreenState();
}

class _OtherRegistrationScreenState extends State<OtherRegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _gender;
  List<String> _roles = []; // 👈 Renamed
  List<TextEditingController> _roleControllers = []; // 👈 Renamed
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.otherId != null) {
      _loadOther(); // 👈
    } else {
      _gender = 'male';
      _setRoles(['']); // 👈
    }
  }

  void _setRoles(List<String> roles) {
    // 👈 Renamed
    _roles = roles;
    for (var controller in _roleControllers) {
      controller.dispose();
    }
    _roleControllers = roles
        .map((role) => TextEditingController(text: role))
        .toList();
  }

  Future<void> _saveOther() async {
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

    final roles =
        _roleControllers // 👈
            .map((controller) => controller.text.trim())
            .where((text) => text.isNotEmpty)
            .toList();

    if (roles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one role')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final db = await DatabaseServices.instance.database;
      final otherData = {
        // 👈
        'clinic_id': widget.clinicId,
        'name': name,
        'age': age,
        'gender': _gender == 'male' ? 'Male' : 'Female',
        'roles': jsonEncode(roles), // 👈 Use roles
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
      };

      if (widget.otherId != null) {
        await db.update(
          'others', // 👈 Correct table name
          otherData,
          where: 'id = ?',
          whereArgs: [widget.otherId], // 👈
        );
      } else {
        await db.insert('others', otherData); // 👈
      }

      Navigator.pop(context, true);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.otherId != null
                ? 'Other updated successfully!'
                : 'Other added successfully!',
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

  Future<void> _loadOther() async {
    // 👈 Renamed
    final db = await DatabaseServices.instance.database;
    final result = await db.query(
      'others', // 👈 Correct table
      where: 'id = ?',
      whereArgs: [widget.otherId], // 👈
    );

    if (result.isEmpty) return;

    final other = result.first;
    final List<String> loadedRoles = List<String>.from(
      jsonDecode(other['roles'].toString()),
    );

    setState(() {
      _nameController.text = other['name'].toString();
      _ageController.text = other['age'].toString();
      _gender = other['gender'] == 'Male' ? 'male' : 'female';
      _emailController.text = other['email'].toString() ?? '';
      _phoneController.text = other['phone'].toString() ?? '';
      _setRoles(loadedRoles.isEmpty ? [''] : loadedRoles); // 👈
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
          if (widget.otherId != null)
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Delete Other"),
                    content: const Text(
                      "Are you sure you want to delete this other staff?",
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
                            'others',
                            where: 'id = ?',
                            whereArgs: [widget.otherId],
                          );
                          Navigator.pop(context, true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Other deleted')),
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
                if (widget.otherId != null)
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
                          text: 'Other', // 👈
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700], // 👈 Use blue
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
                          text: 'Add', // 👈 "an" for Other
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Clrs.black,
                          ),
                        ),
                        TextSpan(
                          text: ' Others', // 👈
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Clrs.blue, // 👈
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

                // ROLES (was Qualifications)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _roles.length, // 👈
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _roleControllers[index], // 👈
                              onChanged: (value) {
                                setState(() {
                                  _roles[index] = value; // 👈
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Role ${index + 1}', // 👈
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
                          if (_roles.length > 1)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  final controller = _roleControllers.removeAt(
                                    index,
                                  ); // 👈
                                  controller.dispose();
                                  _roles.removeAt(index); // 👈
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

                // Add Role Button
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _roleControllers.add(
                        TextEditingController(text: ''),
                      ); // 👈
                      _roles.add(''); // 👈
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
                          'Add Role', // 👈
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
                    onPressed: _isLoading ? null : _saveOther, // 👈
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Clrs.lightBlue, // 👈 Use lightBlue
                      foregroundColor: Clrs.blue,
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
                        color: Clrs.blue,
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
    for (var controller in _roleControllers) {
      // 👈
      controller.dispose();
    }
    super.dispose();
  }
}
