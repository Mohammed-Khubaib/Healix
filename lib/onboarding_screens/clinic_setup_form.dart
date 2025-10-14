import 'package:flutter/material.dart';
import 'package:healix/configs/themes/colors.dart';

class ClinicSetupForm extends StatefulWidget {
  final void Function(String clinicName, String country, String speciality)
  onSubmit;

  const ClinicSetupForm({super.key, required this.onSubmit});

  @override
  State<ClinicSetupForm> createState() => _ClinicSetupFormState();
}

class _ClinicSetupFormState extends State<ClinicSetupForm> {
  final TextEditingController _clinicNameController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _specialityController = TextEditingController();

  final List<String> countries = [
    'United States',
    'Canada',
    'United Kingdom',
    'Australia',
    'Germany',
  ];

  final List<String> specialities = [
    'Cardiology',
    'Dermatology',
    'Pediatrics',
    'Orthopedics',
    'Neurology',
  ];

  void _submitForm() {
    if (_clinicNameController.text.isEmpty ||
        _countryController.text.isEmpty ||
        _specialityController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    widget.onSubmit(
      _clinicNameController.text,
      _countryController.text,
      _specialityController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clinic Name
            TextField(
              controller: _clinicNameController,
              textAlign: TextAlign.justify,
              decoration: InputDecoration(
                labelText: 'Clinic Name',
                hintText: 'Enter your clinic name',
              ),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),

            // Country Dropdown Menu
            DropdownMenu<String>(
              controller: _countryController,
              label: const Text('Select Country'),
              textAlign: TextAlign.center,
              hintText: 'Country',
              width: MediaQuery.of(context).size.width,
              trailingIcon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Clrs.black,
                size: 20,
              ),
              selectedTrailingIcon: const Icon(
                Icons.keyboard_arrow_up_rounded,
                color: Clrs.green,
                size: 20,
              ),
              inputDecorationTheme: Theme.of(
                context,
              ).dropdownMenuTheme.inputDecorationTheme,
              dropdownMenuEntries: countries
                  .map(
                    (String country) => DropdownMenuEntry<String>(
                      value: country,
                      label: country,
                      labelWidget: Center(child: Text(country)),
                    ),
                  )
                  .toList(),
              onSelected: (String? value) {
                setState(() {
                  _countryController.text = value ?? '';
                });
              },
            ),
            const SizedBox(height: 24),

            // Speciality Dropdown Menu
            DropdownMenu<String>(
              controller: _specialityController,
              label: const Text('Select Speciality'),
              textAlign: TextAlign.center,
              width: MediaQuery.of(context).size.width,
              hintText: 'Speciality',
              trailingIcon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Clrs.black,
                size: 20,
              ),
              selectedTrailingIcon: const Icon(
                Icons.keyboard_arrow_up_rounded,
                color: Clrs.green,
                size: 20,
              ),
              inputDecorationTheme: Theme.of(
                context,
              ).dropdownMenuTheme.inputDecorationTheme,
              dropdownMenuEntries: specialities
                  .map(
                    (String speciality) => DropdownMenuEntry<String>(
                      value: speciality,
                      label: speciality,
                      labelWidget: Center(child: Text(speciality)),
                    ),
                  )
                  .toList(),
              onSelected: (String? value) {
                setState(() {
                  _specialityController.text = value ?? '';
                });
              },
            ),
            const SizedBox(height: 32),
            Center(
              child: FloatingActionButton(
                onPressed: _submitForm,
                elevation: 2,
                backgroundColor: Clrs.lightGreen,
                child: Icon(Icons.done_rounded, color: Clrs.green, size: 25),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _clinicNameController.dispose();
    _countryController.dispose();
    _specialityController.dispose();
    super.dispose();
  }
}
