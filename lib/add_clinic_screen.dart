// add_clinic_screen.dart
import 'package:flutter/material.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/onboarding_screens/clinic_setup_form.dart';
import 'package:healix/services/database_services.dart';

class AddClinicScreen extends StatelessWidget {
  const AddClinicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'New Clinic',
          style: textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Clrs.black,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.navigate_before_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ClinicSetupForm(
        onSubmit: (name, country, specialty) async {
          try {
            await DatabaseServices.instance.addClinic({
              'name': name,
              'country': country,
              'specialty': specialty,
            });

            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Clinic "$name" added!'),
                backgroundColor: Colors.green,
              ),
            );

            // Go back to Home (which will auto-refresh and show new clinic)
            if (context.mounted) {
              Navigator.of(context).pop();
            }
          } catch (e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Failed to add clinic: $e')));
          }
        },
      ),
    );
  }
}
