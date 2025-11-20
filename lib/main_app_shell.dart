// main_app_shell.dart
import 'package:flutter/material.dart';
import 'package:healix/appoitments_screen.dart';
import 'package:healix/history.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/home.dart';
import 'package:healix/services/database_services.dart';

class MainAppShell extends StatefulWidget {
  const MainAppShell({super.key});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _currentIndex = 0;
  int? _clinicId; // 👈 Store clinic ID
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClinicId();
  }

  Future<void> _loadClinicId() async {
    final db = await DatabaseServices.instance.database;
    final result = await db.query(
      'clinics',
      limit: 1, // assuming single clinic for now
    );
    if (result.isNotEmpty) {
      setState(() {
        _clinicId = result.first['id'] as int;
        _isLoading = false;
      });
    } else {
      // This shouldn't happen (since MainAppShell is only shown after onboarding)
      // But handle gracefully
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _clinicId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<Widget> _pages = [
      Home(clinicId: _clinicId!), // Pass clinicId
      AppointmentsScreen(clinicId: _clinicId!), // Pass clinicId
      History(clinicId: _clinicId!), // Pass clinicId
    ];

    final Color _inactiveColor = Clrs.grey;
    final Color _activeColor =
        Clrs.green; // or Clrs.green if that's your primary

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Clrs.white,
        elevation: 8,
        selectedItemColor: _activeColor,
        unselectedItemColor: _inactiveColor,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_today_outlined),
            activeIcon: const Icon(Icons.calendar_today),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history_outlined),
            activeIcon: const Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
