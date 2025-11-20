// lib/history.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/patient_history_details_screen.dart';
import 'package:healix/services/database_services.dart';

class History extends StatefulWidget {
  final int clinicId;
  const History({super.key, required this.clinicId});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _patients = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchPatients(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _patients = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final db = await DatabaseServices.instance.database;
      final patients = await db.query(
        'patients',
        where: 'clinic_id = ? AND (name LIKE ? OR contact_info LIKE ?)',
        whereArgs: [widget.clinicId, '%$query%', '%$query%'],
        orderBy: 'name ASC',
      );

      if (!mounted) return;
      setState(() {
        _patients = patients;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Search error: $e')));
      setState(() {
        _isLoading = false;
      });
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _searchPatients,
              decoration: InputDecoration(
                hintText: 'Search by name or phone',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _patients.isEmpty
                ? const Center(
                    child: Text(
                      'Enter name or phone to search',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : _buildPatientList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientList() {
    return ListView.builder(
      itemCount: _patients.length,
      itemBuilder: (context, index) {
        final patient = _patients[index];
        return _buildPatientCard(patient, index);
      },
    );
  }

  Widget _buildPatientCard(Map<String, dynamic> patient, int index) {
    final lightColors = [Clrs.lightGreen, Clrs.lightBlue, Clrs.lightYellow];
    final colors = [Clrs.green, Clrs.blue, Clrs.yellow];
    final colorIndex = index % colors.length;
    final bgColor = lightColors[colorIndex];
    final textColor = colors[colorIndex];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${patient['gender']} • ${patient['age']} Yrs.',
          style: const TextStyle(),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PatientHistoryDetailsScreen(
                patientId: patient['id'] as int,
                clinicId: widget.clinicId,
              ),
            ),
          );
        },
      ),
    );
  }
}
