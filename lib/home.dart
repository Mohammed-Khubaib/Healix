// lib/home.dart
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/add_clinic_screen.dart';
import 'package:healix/charts/cumulative_revenue_line_chart.dart';
import 'package:healix/charts/daily_appointments_bar_chart.dart';
import 'package:healix/charts/patient_type_pie_chart.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/members_screens/assistantscreen.dart';
import 'package:healix/members_screens/doctorscreen.dart';
import 'package:healix/members_screens/otherscreen.dart';
import 'package:healix/members_screens/patientscreen.dart';
import 'package:healix/onboarding_screens/onboarding_screens.dart';
import 'package:healix/services/database_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Home extends StatefulWidget {
  final int clinicId;
  const Home({super.key, required this.clinicId});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> _clinics = [];
  bool _isLoading = true;
  String? _error;
  int? _selectedClinicIndex;
  List<int> _counts = [0, 0, 0, 0]; // [patients, doctors, assistants, others]

  // Chart data
  List<Map<String, dynamic>> _dailyAppointments = [];
  Map<String, int> _patientTypes = {'new': 0, 'returning': 0};
  List<Map<String, dynamic>> _revenueData = [];
  bool _chartsLoading = false;

  Future<void> _loadCountsForClinic(int clinicId) async {
    final counts = await Future.wait([
      DatabaseServices.instance.getPatientCount(clinicId),
      DatabaseServices.instance.getDoctorCount(clinicId),
      DatabaseServices.instance.getAssistantCount(clinicId),
      DatabaseServices.instance.getOtherCount(clinicId),
    ]);

    if (mounted) {
      setState(() {
        _counts = counts;
        for (int i = 0; i < _statCards.length; i++) {
          _statCards[i]['count'] = _counts[i];
        }
      });
    }
  }

  Future<void> _loadChartData(int clinicId) async {
    setState(() {
      _chartsLoading = true;
    });
    try {
      final db = DatabaseServices.instance;
      final daily = await db.getDailyAppointmentsByStatus(clinicId);
      final patients = await db.getPatientTypeCounts(clinicId);
      final revenue = await db.getCumulativeRevenue(clinicId);

      if (!mounted) return;
      setState(() {
        _dailyAppointments = daily;
        _patientTypes = patients;
        _revenueData = revenue;
        _chartsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading charts: $e')));
      setState(() {
        _chartsLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadClinics();
  }

  final List<Map<String, dynamic>> _statCards = [
    {
      'icon': 'assets/icons/patient.svg',
      'count': 0,
      'title': 'Patient',
      'color': Clrs.green,
      'lightColor': Clrs.lightGreen,
      'type': 'patient',
    },
    {
      'icon': 'assets/icons/doctor.svg',
      'count': 0,
      'title': 'Doctor',
      'color': Clrs.yellow,
      'lightColor': Clrs.lightYellow,
      'type': 'doctor',
    },
    {
      'icon': 'assets/icons/assistant.svg',
      'count': 0,
      'title': 'Assistant',
      'color': Clrs.pink,
      'lightColor': Clrs.lightPink,
      'type': 'assistant',
    },
    {
      'icon': 'assets/icons/others.svg',
      'count': 0,
      'title': 'Other',
      'color': Clrs.blue,
      'lightColor': Clrs.lightBlue,
      'type': 'other',
    },
  ];

  Future<void> _loadClinics() async {
    try {
      final clinics = await DatabaseServices.instance.getAllClinics();
      if (mounted) {
        setState(() {
          _clinics = clinics;
          _error = null;
          _isLoading = false;
          if (clinics.isNotEmpty && _selectedClinicIndex == null) {
            _selectedClinicIndex = 0;
            final firstClinicId = clinics[0]['id'] as int;
            _loadCountsForClinic(firstClinicId);
            _loadChartData(firstClinicId);
          }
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

  void _selectClinic(int index) {
    setState(() {
      _selectedClinicIndex = index;
    });
    final clinicId = _clinics[index]['id'] as int;
    _loadCountsForClinic(clinicId);
    _loadChartData(clinicId);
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
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: _buildDrawer(),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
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
            TextButton(onPressed: _loadClinics, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_clinics.isEmpty) {
      return const Center(
        child: Text(
          'No clinics added yet.\nComplete onboarding to add one!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    } else {
      return RefreshIndicator(
        onRefresh: () async {
          await _loadClinics();
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  height: 70,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _clinics.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _clinics.length) {
                        return _buildAddClinicCard();
                      } else {
                        final clinic = _clinics[index];
                        return _buildClinicCard(clinic, index);
                      }
                    },
                  ),
                ),
              ),
              if (_selectedClinicIndex != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 24),
                  child: Text(
                    '${_clinics[_selectedClinicIndex!]['name']}',
                    // '${_clinics[_selectedClinicIndex!]['name']} is selected currently!',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Clrs.green,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Stat Cards
              SizedBox(
                height: 150,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _statCards.length,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8,
                  ),
                  itemBuilder: (context, index) {
                    final card = _statCards[index];
                    return _buildStatCard(
                      iconPath: card['icon'] as String,
                      count: card['count'] as int,
                      title: card['title'] as String,
                      color: card['color'] as Color,
                      lightColor: card['lightColor'] as Color,
                      cardType: card['type'] as String,
                    );
                  },
                ),
              ),

              // ===== DASHBOARD CHARTS =====
              const Divider(height: 40),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Appointments (Last 7 Days)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: _chartsLoading
                    ? const Center(child: CircularProgressIndicator())
                    : DailyAppointmentsBarChart(data: _dailyAppointments),
              ),
              const Divider(height: 40),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Patient Types',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _chartsLoading
                    ? const Center(child: CircularProgressIndicator())
                    : PatientTypePieChart(
                        newPatients: _patientTypes['new']!,
                        returningPatients: _patientTypes['returning']!,
                      ),
              ),
              const Divider(height: 40),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Revenue (Last 30 Days)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 250,
                child: _chartsLoading
                    ? const Center(child: CircularProgressIndicator())
                    : CumulativeRevenueLineChart(data: _revenueData),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Clrs.lightGreen),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SvgPicture.asset(
                    'assets/icons/app_logo.svg',
                    width: 40,
                    height: 40,
                  ),
                ),
                const Text(
                  'Healix',
                  style: TextStyle(
                    color: Clrs.green,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.settings_backup_restore,
              color: Clrs.green,
            ),
            title: const Text('Reset Database'),
            onTap: _confirmResetDatabase,
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Clrs.red),
            title: const Text('Log Out'),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  void _confirmResetDatabase() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Reset'),
        content: const Text(
          'This will delete all data (clinics, patients, appointments) and cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetDatabase();
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _resetDatabase() async {
    await DatabaseServices.instance.resetDatabase();
    if (!context.mounted) return;
    // Clear SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // or just await prefs.remove('activeClinicId');
    _logout();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Database reset successfully!')),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performLogout();
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _performLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingScreens()),
      (route) => false,
    );
  }

  Widget _buildClinicCard(Map<String, dynamic> clinic, int index) {
    final isSelected = _selectedClinicIndex == index;

    return GestureDetector(
      onTap: () => _selectClinic(index),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 150,
        decoration: BoxDecoration(
          color: isSelected ? Clrs.lightPurple : Colors.white,
          border: Border.all(
            color: isSelected ? Clrs.purple : Colors.black,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                clinic['name'] ?? 'Unnamed Clinic',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isSelected ? Clrs.purple : Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                children: [
                  Icon(
                    Icons.medical_services,
                    size: 14,
                    color: isSelected ? Clrs.purple : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      clinic['specialty'] ?? '—',
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected ? Clrs.purple : Colors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddClinicCard() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddClinicScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 150,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: DottedBorder(
            options: RectDottedBorderOptions(
              strokeWidth: 3,
              color: Clrs.grey,
              dashPattern: [6, 4],
              padding: const EdgeInsets.all(1),
            ),
            child: Center(
              child: Container(
                color: Clrs.appBackground,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, size: 32, color: Clrs.green),
                    const SizedBox(height: 3),
                    Text(
                      'Clinic',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String iconPath,
    required int count,
    required String title,
    required Color color,
    required Color lightColor,
    required String cardType,
  }) {
    return GestureDetector(
      onTap: () {
        if (_selectedClinicIndex == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please select a clinic first')),
          );
          return;
        }

        final clinicId = _clinics[_selectedClinicIndex!]['id'] as int;
        Widget screen;

        switch (cardType) {
          case 'patient':
            screen = PatientScreen(clinicId: clinicId);
            break;
          case 'doctor':
            screen = DoctorScreen(clinicId: clinicId);
            break;
          case 'assistant':
            screen = AssistantScreen(clinicId: clinicId);
            break;
          case 'other':
            screen = OtherScreen(clinicId: clinicId);
            break;
          default:
            return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
      child: SizedBox(
        width: 120,
        height: 200,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: lightColor,
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 50,
                height: 50,
                child: SvgPicture.asset(iconPath, fit: BoxFit.contain),
              ),
              const SizedBox(height: 4),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
