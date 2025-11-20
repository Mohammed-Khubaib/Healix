// lib/members_screens/assistant_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';
import 'package:healix/registration_screens/assistant_registration.dart'; // Updated import
import 'dart:convert';

class AssistantScreen extends StatefulWidget {
  final int clinicId;
  const AssistantScreen({super.key, required this.clinicId});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  List<Map<String, dynamic>> _assistants = []; // 👈 Renamed
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAssistants(); // 👈 Renamed
  }

  Future<void> _loadAssistants() async {
    // 👈 Renamed
    try {
      final db = await DatabaseServices.instance.database;
      final assistants = await db.query(
        // 👈 Query assistants table
        'assistants', // 👈 Correct table name
        where: 'clinic_id = ?',
        whereArgs: [widget.clinicId],
      );

      if (mounted) {
        setState(() {
          _assistants = assistants; // 👈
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
          'Assistants', // 👈 Updated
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
                  AssistantRegistrationScreen(clinicId: widget.clinicId), // 👈
            ),
          );
          if (result == true) {
            _loadAssistants(); // 👈
          }
        },
        child: const Icon(Icons.add_rounded, size: 30),
        backgroundColor: Clrs.white,
        foregroundColor: Clrs.pink, // 👈 Use pink (from your _statCards)
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Clrs.pink, width: 2), // 👈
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
            TextButton(
              onPressed: _loadAssistants,
              child: const Text('Retry'),
            ), // 👈
          ],
        ),
      );
    }

    if (_assistants.isEmpty) {
      // 👈
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/assistant.svg', // 👈 Use assistant icon
              width: 150,
              height: 150,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            Text(
              'No Assistants Added Yet', // 👈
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
            'assets/icons/assistant.svg', // 👈
            width: 150,
            height: 150,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 24),
          Text(
            'Assistants of Clinic', // 👈
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Clrs.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: _assistants.length, // 👈
              itemBuilder: (context, index) {
                final assistant = _assistants[index]; // 👈
                final name = assistant['name'] as String;
                final qualificationsJson =
                    assistant['qualifications'] as String;
                final qualifications =
                    jsonDecode(qualificationsJson) as List<dynamic>;
                final firstQualification = qualifications.isNotEmpty
                    ? qualifications[0]
                    : 'No Qualifications';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Clrs.lightPink, // 👈 Use lightPink (from _statCards)
                    border: Border.all(
                      color: Clrs.pink, // 👈
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: SvgPicture.asset(
                      'assets/icons/assistant.svg', // 👈
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                    ),
                    title: Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Clrs.pink, // 👈
                      ),
                    ),
                    subtitle: Text(
                      firstQualification,
                      style: TextStyle(fontSize: 14, color: Clrs.pink), // 👈
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Clrs.pink, // 👈
                    ),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AssistantRegistrationScreen(
                            clinicId: widget.clinicId,
                            assistantId:
                                assistant['id']
                                    as int, // 👈 Still works (ID is ID)
                          ),
                        ),
                      );
                      if (result == true) {
                        _loadAssistants();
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
