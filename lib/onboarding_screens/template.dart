import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/onboarding_screens/clinic_setup_form.dart';

// Create a config class for Template
class TemplateConfig {
  final String title;
  final String screenIcon;
  final Color highlightedTextColor;
  final String? subTitle;
  final String? highlightedText;
  final bool needBackButton;
  final bool needForwardButton;
  final bool needBiometricButton;
  final bool needAddButton;
  final bool needSubTitle;
  final bool needClinicSetupForm;
  final VoidCallback? onBackButtonPressed;
  final VoidCallback? onForwardButtonPressed;
  final VoidCallback? onBiometricButtonPressed;
  final VoidCallback? onAddButtonPressed;
  final Future<void> Function(String, String, String)? onClinicSetupForm;

  const TemplateConfig({
    required this.title,
    required this.screenIcon,
    required this.highlightedTextColor,
    this.subTitle,
    this.highlightedText,
    this.needBackButton = false,
    this.needForwardButton = false,
    this.needBiometricButton = false,
    this.needAddButton = false,
    this.needSubTitle = false,
    this.needClinicSetupForm = false,
    this.onBackButtonPressed,
    this.onForwardButtonPressed,
    this.onBiometricButtonPressed,
    this.onAddButtonPressed,
    this.onClinicSetupForm,
  });
}

// Updated Template widget
class Template extends StatefulWidget {
  final TemplateConfig config;

  const Template({super.key, required this.config});

  @override
  State<Template> createState() => _TemplateState();
}

class _TemplateState extends State<Template> {
  @override
  Widget build(BuildContext context) {
    final cfg = widget.config;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo
                  SvgPicture.asset(cfg.screenIcon),
                  const SizedBox(height: 40),

                  // Title
                  Text(
                    cfg.title,
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: Clrs.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),

                  // Highlighted text with stroke and fill
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Stroke (outline)
                      Text(
                        cfg.highlightedText ?? 'Healix',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 2.0
                            ..color = Clrs.black,
                        ),
                      ),
                      // Fill
                      Text(
                        cfg.highlightedText ?? 'Healix',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          foreground: Paint()
                            ..style = PaintingStyle.fill
                            ..color = cfg.highlightedTextColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Subtitle
                  if (cfg.needSubTitle && cfg.subTitle != null)
                    Text(
                      cfg.subTitle!,
                      style: TextStyle(
                        fontSize: 18,
                        color: Clrs.grey,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),

                  const SizedBox(height: 16),

                  // Clinic setup form
                  if (cfg.needClinicSetupForm && cfg.onClinicSetupForm != null)
                    ClinicSetupForm(onSubmit: cfg.onClinicSetupForm!),
                ],
              ),
            ),
          ),
        ),
      ),

      // Floating Action Buttons
      floatingActionButton: Stack(
        children: [
          // Left FAB: Back button
          if (cfg.needBackButton)
            Positioned(
              left: 20,
              bottom: 10,
              child: FloatingActionButton(
                onPressed: cfg.onBackButtonPressed ?? () {},
                elevation: 0,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Clrs.black,
                  size: 20,
                ),
              ),
            ),

          // Center FAB: Biometric authentication
          if (cfg.needBiometricButton)
            Positioned(
              left: 0,
              right: 0,
              bottom: 20,
              child: Center(
                child: FloatingActionButton(
                  onPressed: cfg.onBiometricButtonPressed ?? () {},
                  elevation: 2,
                  child: Icon(Icons.fingerprint, color: Clrs.black, size: 32),
                ),
              ),
            ),

          // Right FABs stacked vertically
          if (cfg.needForwardButton || cfg.needAddButton)
            Positioned(
              right: 20,
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Add button
                  if (cfg.needAddButton)
                    FloatingActionButton(
                      onPressed: cfg.onAddButtonPressed ?? () {},
                      elevation: 0,
                      child: Icon(
                        Icons.add_rounded,
                        color: Clrs.black,
                        size: 26,
                      ),
                    ),
                  const SizedBox(height: 5),

                  // Forward button
                  if (cfg.needForwardButton)
                    FloatingActionButton(
                      onPressed: cfg.onForwardButtonPressed ?? () {},
                      elevation: 0,
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Clrs.black,
                        size: 20,
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
        ],
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
