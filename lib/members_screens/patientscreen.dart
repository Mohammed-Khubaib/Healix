// patient_screen.dart
import 'package:flutter/material.dart';
import 'package:healix/configs/settings/constants/constants.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/onboarding_screens/addProfileScreen.dart';
import 'package:healix/onboarding_screens/template.dart';

class PatientScreen extends StatelessWidget {
  const PatientScreen({super.key});

  get _controller => null;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Patient',
          style: textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Clrs.black,
          ),
        ),
      ),
      body: Template(
        config: TemplateConfig(
          title: 'List of Patients in your',
          screenIcon: patient,
          highlightedTextColor: Clrs.green,
          highlightedText: 'Clinic',
          needForwardButton: true,
          needAddButton: true,
          onForwardButtonPressed: () {
            // Action on forward button press
            _controller.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeIn,
            );
          },
          onAddButtonPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddProfileScreen()),
            );
          },
        ),
      ),
    );
  }
}
