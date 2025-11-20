import 'package:flutter/material.dart';
import 'package:healix/home.dart';
import 'package:healix/main_app_shell.dart';

import 'package:healix/onboarding_screens/onboarding_screens.dart';
import 'package:healix/services/database_services.dart'; // your current screen

class HomeGate extends StatefulWidget {
  const HomeGate({super.key});

  @override
  State<HomeGate> createState() => _HomeGateState();
}

class _HomeGateState extends State<HomeGate> {
  bool _checked = false;
  bool _shouldShowOnboarding = true;

  @override
  void initState() {
    super.initState();
    _checkIfClinicExists();
  }

  Future<void> _checkIfClinicExists() async {
    final db = DatabaseServices.instance;
    final exists = await db.clinicExists();
    if (mounted) {
      setState(() {
        _checked = true;
        _shouldShowOnboarding = !exists;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Navigate based on whether clinic was set up
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => _shouldShowOnboarding
              ? const OnboardingScreens()
              : const MainAppShell(), // your real home screen
        ),
      );
    });

    return const Scaffold(); // blank while redirecting
  }
}
