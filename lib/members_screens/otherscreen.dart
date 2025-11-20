// lib/members_screens/other_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';
import 'package:healix/registration_screens/other_registration.dart'; // Updated import
import 'dart:convert';

class OtherScreen extends StatefulWidget {
  final int clinicId;
  const OtherScreen({super.key, required this.clinicId});

  @override
  State<OtherScreen> createState() => _OtherScreenState();
}

class _OtherScreenState extends State<OtherScreen> {
  List<Map<String, dynamic>> _others = []; // 👈 Renamed
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOthers(); // 👈 Renamed
  }

  Future<void> _loadOthers() async {
    // 👈 Renamed
    try {
      final db = await DatabaseServices.instance.database;
      final others = await db.query(
        'others', // 👈 Correct table name
        where: 'clinic_id = ?',
        whereArgs: [widget.clinicId],
      );

      if (mounted) {
        setState(() {
          _others = others; // 👈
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
          'Others', // 👈 Updated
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
                  OtherRegistrationScreen(clinicId: widget.clinicId), // 👈
            ),
          );
          if (result == true) {
            _loadOthers(); // 👈
          }
        },
        child: const Icon(Icons.add_rounded, size: 30),
        backgroundColor: Clrs.white,
        foregroundColor: Clrs.blue, // 👈 Use blue (from your _statCards)
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Clrs.blue, width: 2), // 👈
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
              onPressed: _loadOthers,
              child: const Text('Retry'),
            ), // 👈
          ],
        ),
      );
    }

    if (_others.isEmpty) {
      // 👈
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/others.svg', // 👈 Use others icon
              width: 150,
              height: 150,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            Text(
              'No Others Added Yet', // 👈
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
            'assets/icons/others.svg', // 👈
            width: 150,
            height: 150,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 24),
          Text(
            'Others of Clinic', // 👈
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Clrs.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: _others.length, // 👈
              itemBuilder: (context, index) {
                final other = _others[index]; // 👈
                final name = other['name'] as String;
                final rolesJson = other['roles'] as String; // 👈 Use roles
                final roles = jsonDecode(rolesJson) as List<dynamic>;
                final firstRole = roles.isNotEmpty ? roles[0] : 'No Role';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Clrs.lightBlue, // 👈 Use lightBlue (from _statCards)
                    border: Border.all(
                      color: Clrs.blue, // 👈
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: SvgPicture.asset(
                      'assets/icons/others.svg', // 👈
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                    ),
                    title: Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Clrs.blue, // 👈
                      ),
                    ),
                    subtitle: Text(
                      firstRole,
                      style: TextStyle(fontSize: 14, color: Clrs.blue), // 👈
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Clrs.blue, // 👈
                    ),
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OtherRegistrationScreen(
                            clinicId: widget.clinicId,
                            otherId: other['id'] as int, // 👈
                          ),
                        ),
                      );
                      if (result == true) {
                        _loadOthers();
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
