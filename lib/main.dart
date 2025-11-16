import 'package:flutter/material.dart';
import 'package:healix/home_gate.dart';
import 'package:healix/onboarding_screens/clinic_setup_form.dart';
import 'package:healix/onboarding_screens/onboarding_screens.dart';
import 'configs/themes/app_theme.dart';

void main() {
  runApp(const HealixApp());
}

class HealixApp extends StatelessWidget {
  const HealixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Healix',
      themeMode: ThemeMode.light,
      theme: AppTheme.lightThemeMode(context),
      home: HomeGate(),
      routes: {},
    );
  }
}
