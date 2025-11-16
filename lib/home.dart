import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/add_clinic_screen.dart';
import 'package:healix/members_screens/doctorscreen.dart';
import 'package:healix/members_screens/otherscreen.dart';
import 'package:healix/members_screens/patientscreen.dart';
import 'package:healix/members_screens/technicianscreen.dart';
import 'package:healix/services/database_services.dart';
import 'package:healix/configs/themes/colors.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> _clinics = [];
  bool _isLoading = true;
  String? _error;
  int? _selectedClinicIndex;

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
      'screen': PatientScreen(), // 👈
    },
    {
      'icon': 'assets/icons/doctor.svg',
      'count': 0,
      'title': 'Assistant',
      'color': Clrs.yellow,
      'lightColor': Clrs.lightYellow,
      'screen': DoctorScreen(), // 👈
    },
    {
      'icon': 'assets/icons/assistant.svg',
      'count': 0,
      'title': 'Technician',
      'color': Clrs.pink,
      'lightColor': Clrs.lightPink,
      'screen': TechnicianScreen(), // 👈
    },
    {
      'icon': 'assets/icons/others.svg',
      'count': 0,
      'title': 'Other',
      'color': Clrs.blue,
      'lightColor': Clrs.lightBlue,
      'screen': OtherScreen(), // 👈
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
          // ✅ Auto-select the first clinic if available
          if (clinics.isNotEmpty && _selectedClinicIndex == null) {
            _selectedClinicIndex = 0;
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
          IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: _loadClinics,
          ),
        ],
      ),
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
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _clinics.length + 1, // 👈 +1 for "Add" card
                itemBuilder: (context, index) {
                  if (index == _clinics.length) {
                    // This is the "Add New Clinic" card
                    return _buildAddClinicCard();
                  } else {
                    final clinic = _clinics[index];
                    return _buildClinicCard(clinic, index);
                  }
                },
              ),
            ),
          ),
          // 👇 Selected clinic message
          if (_selectedClinicIndex != null)
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              child: Text(
                '${_clinics[_selectedClinicIndex!]['name']} is selected currently!',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Clrs.green,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Horizontally scrollable stat cards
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
                  onTap: () {
                    // Navigate to the associated screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => card['screen'] as Widget,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      );
    }
  }

  Widget _buildClinicCard(Map<String, dynamic> clinic, int index) {
    final isSelected = _selectedClinicIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedClinicIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        width: 150,
        decoration: BoxDecoration(
          color: isSelected ? Clrs.white : Colors.white,
          border: Border.all(
            color: isSelected ? Clrs.green : Colors.black,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [] // optionally remove shadow when selected for cleaner look
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                clinic['name'] ?? 'Unnamed Clinic',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isSelected ? Clrs.green : Colors.black,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // const SizedBox(height: 3),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 14,
                    color: isSelected ? Clrs.green : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      clinic['country'] ?? '—',
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected ? Clrs.green : Colors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              // const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.medical_services,
                    size: 14,
                    color: isSelected ? Clrs.green : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      clinic['specialty'] ?? '—',
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected ? Clrs.green : Colors.grey,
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
              padding: const EdgeInsets.all(1), // match your inner padding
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
    required VoidCallback onTap, // 👈 Add this
  }) {
    return GestureDetector(
      onTap: onTap, // 👈 Make it tappable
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
