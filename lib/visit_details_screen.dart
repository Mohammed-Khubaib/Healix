// lib/screens/visit_details_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:healix/configs/themes/colors.dart';
import 'package:healix/services/database_services.dart';

class VisitDetailsScreen extends StatefulWidget {
  final int appointmentId;
  final int clinicId;

  const VisitDetailsScreen({
    super.key,
    required this.appointmentId,
    required this.clinicId,
  });

  @override
  State<VisitDetailsScreen> createState() => _VisitDetailsScreenState();
}

class _VisitDetailsScreenState extends State<VisitDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _medicinesController = TextEditingController();
  final _chargesController = TextEditingController();
  final _noteController = TextEditingController();

  bool _isLoading = true;
  List<String> _medicines = [];

  @override
  void initState() {
    super.initState();
    _loadVisitData();
  }

  Future<void> _loadVisitData() async {
    try {
      final db = await DatabaseServices.instance.database;
      final result = await db.query(
        'visits',
        where: 'appointment_id = ?',
        whereArgs: [widget.appointmentId],
      );

      if (result.isNotEmpty) {
        final visit = result.first;
        final medicinesJson = visit['medicines'] as String?;
        _medicines = medicinesJson != null && medicinesJson.isNotEmpty
            ? List<String>.from(jsonDecode(medicinesJson))
            : [];

        _chargesController.text =
            (visit['total_charges'] as double?)?.toString() ?? '';
        _noteController.text = visit['note'] as String? ?? '';
      }
    } catch (e) {
      // Ignore or show error
    }
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveVisit() async {
    if (!_formKey.currentState!.validate()) return;

    final medicines = _medicines;
    final chargesText = _chargesController.text.trim();
    final note = _noteController.text.trim();

    final totalCharges = chargesText.isEmpty
        ? 0.0
        : double.tryParse(chargesText) ?? 0.0;

    final db = await DatabaseServices.instance.database;

    final visitData = {
      'appointment_id': widget.appointmentId,
      'note': note.isEmpty ? null : note,
      'total_charges': totalCharges,
      'medicines': medicines.isEmpty ? null : jsonEncode(medicines),
    };

    try {
      // Start a transaction to update both visits AND appointments
      await db.transaction((txn) async {
        // 1. Save/update visit
        final existing = await txn.query(
          'visits',
          where: 'appointment_id = ?',
          whereArgs: [widget.appointmentId],
        );

        if (existing.isNotEmpty) {
          await txn.update(
            'visits',
            visitData,
            where: 'id = ?',
            whereArgs: [existing.first['id']],
          );
        } else {
          await txn.insert('visits', visitData);
        }

        // 2. ✅ UPDATE APPOINTMENT STATUS TO 'completed'
        await txn.update(
          'appointments',
          {'status': 'completed'},
          where: 'id = ?',
          whereArgs: [widget.appointmentId],
        );
      });

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving visit: $e')));
    }
  }

  void _addMedicine() {
    final med = _medicinesController.text.trim();
    if (med.isEmpty) return;

    setState(() {
      _medicines.add(med);
      _medicinesController.clear();
    });
  }

  void _removeMedicine(int index) {
    setState(() {
      _medicines.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visit Details'),
        actions: [
          IconButton(onPressed: _saveVisit, icon: const Icon(Icons.check)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Medicines
                    const Text(
                      'Prescribed Medicines',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _medicinesController,
                            decoration: const InputDecoration(
                              hintText: 'e.g. Paracetamol',
                              border: OutlineInputBorder(),
                            ),
                            onFieldSubmitted: (_) => _addMedicine(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _addMedicine,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Clrs.lightGreen,
                            foregroundColor: Clrs.green,
                          ),
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._medicines.asMap().entries.map((entry) {
                      return Dismissible(
                        key: Key('med_${entry.key}'),
                        onDismissed: (_) => _removeMedicine(entry.key),
                        background: Container(color: Colors.red),
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            title: Text(entry.value),
                            trailing: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => _removeMedicine(entry.key),
                            ),
                          ),
                        ),
                      );
                    }).toList(),

                    const SizedBox(height: 24),

                    // Charges
                    TextFormField(
                      controller: _chargesController,
                      decoration: const InputDecoration(
                        labelText: 'Total Charges (\$)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (double.tryParse(value) == null) {
                            return 'Enter a valid number';
                          }
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // Note
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(
                        labelText: 'Note',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 5,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
