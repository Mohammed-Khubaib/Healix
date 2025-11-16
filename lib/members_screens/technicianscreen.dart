import 'package:flutter/material.dart';
import 'package:healix/configs/themes/colors.dart';

class TechnicianScreen extends StatelessWidget {
  const TechnicianScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Technician',
          style: textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Clrs.black,
          ),
        ),
      ),
      body: const Center(child: Text('Technician List')),
    );
  }
}
