import 'package:flutter/material.dart';
import 'package:healix/configs/settings/constants/constants.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/onboarding_screens/addProfileScreen.dart';
import 'package:healix/onboarding_screens/template.dart';
import 'package:healix/services/database_services.dart';
import 'package:local_auth/local_auth.dart';

class OnboardingScreens extends StatefulWidget {
  const OnboardingScreens({super.key});

  @override
  State<OnboardingScreens> createState() => _OnboardingScreensState();
}

class _OnboardingScreensState extends State<OnboardingScreens> {
  final PageController _controller = PageController();
  bool _isAuthenticated = false;
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            physics: _isAuthenticated
                ? const NeverScrollableScrollPhysics()
                : const AlwaysScrollableScrollPhysics(),
            onPageChanged: (index) {
              if (index >= 3 && !_isAuthenticated) {
                _controller.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeIn,
                );
              }
            },
            children: [
              // Page 0: Initial screen
              Template(
                config: TemplateConfig(
                  title: 'Manage Your Clinics with',
                  screenIcon: appIcon,
                  highlightedTextColor: Clrs.green,
                  subTitle:
                      'Spend More time with patients,\nless time with paperwork',
                  needSubTitle: true,
                  needForwardButton: true,
                  onForwardButtonPressed: () {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                ),
              ),

              // Page 1: No internet required
              Template(
                config: TemplateConfig(
                  title: 'No Internet Required to Use',
                  screenIcon: noWifi,
                  highlightedTextColor: Clrs.pink,
                  subTitle:
                      'You do not need to be connected with the Internet to use the Healix app',
                  needSubTitle: true,
                  needBackButton: true,
                  needForwardButton: true,
                  onBackButtonPressed: () {
                    _controller.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                  onForwardButtonPressed: () {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                ),
              ),

              // Page 2: Biometric authentication (gate)
              Template(
                config: TemplateConfig(
                  title: 'Securely store clinic data on',
                  screenIcon: secure,
                  highlightedTextColor: Clrs.yellow,
                  subTitle:
                      'You do not need to store the data on a remote location, it can be available to you locally on your own device securely',
                  needSubTitle: true,
                  needBiometricButton: true,
                  onBiometricButtonPressed: () async {
                    if (!_isAuthenticated) {
                      final bool canAuthenticateWithBiometrics =
                          await _auth.canCheckBiometrics;

                      if (canAuthenticateWithBiometrics) {
                        final bool didAuthenticate = await _auth.authenticate(
                          localizedReason:
                              'Authenticate, please authenticate to access the Healix app',
                          options: const AuthenticationOptions(
                            biometricOnly: false,
                            stickyAuth: true,
                          ),
                        );

                        if (didAuthenticate) {
                          setState(() {
                            _isAuthenticated = true;
                          });
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeIn,
                          );
                        }
                      }
                    } else {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                    }
                  },
                ),
              ),

              // Page 3: Create clinic profile
              Template(
                config: TemplateConfig(
                  title: 'Create a Clinic Profile with',
                  screenIcon: appIcon,
                  highlightedTextColor: Clrs.green,
                  needClinicSetupForm: true,
                  onClinicSetupForm: (clinicName, country, speciality) async {
                    // Save to database FIRST
                    await DatabaseServices.instance.addClinic({
                      DatabaseServices.instance.clinicName: clinicName,
                      DatabaseServices.instance.clinicCountry: country,
                      DatabaseServices.instance.clinicSpecialty: speciality,
                    });

                    // THEN navigate to next page
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeIn,
                    );
                  },
                ),
              ),

              // Page 4: Add Doctor Profile
              Template(
                config: TemplateConfig(
                  title: 'List of Doctors in your',
                  screenIcon: doctor,
                  highlightedTextColor: Clrs.yellow,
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
                ),
              ),
              Template(
                config: TemplateConfig(
                  title: 'List of Assistants in your',
                  screenIcon: assistant,
                  highlightedTextColor: Clrs.pink,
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
                ),
              ),
              Template(
                config: TemplateConfig(
                  title: 'List of Technicians in your',
                  screenIcon: others,
                  highlightedTextColor: Clrs.blue,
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
                ),
              ),
              Template(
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
                      MaterialPageRoute(
                        builder: (context) => const AddProfileScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
