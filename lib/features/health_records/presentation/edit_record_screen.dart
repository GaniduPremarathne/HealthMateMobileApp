import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/models/health_record.dart';
import '../../../core/providers/health_record_provider.dart';

class EditRecordScreen extends StatefulWidget {
  final HealthRecord record;
  const EditRecordScreen({super.key, required this.record});

  @override
  State<EditRecordScreen> createState() => _EditRecordScreenState();
}

class _EditRecordScreenState extends State<EditRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _stepsCtrl;
  late TextEditingController _caloriesCtrl;
  late TextEditingController _waterCtrl;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _stepsCtrl = TextEditingController(text: widget.record.steps.toString());
    _caloriesCtrl =
        TextEditingController(text: widget.record.calories.toString());
    _waterCtrl = TextEditingController(text: widget.record.water.toString());
    _selectedDate = DateFormat('yyyy-MM-dd').parse(widget.record.date);
  }

  @override
  void dispose() {
    _stepsCtrl.dispose();
    _caloriesCtrl.dispose();
    _waterCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: _selectedDate,
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final formatter = DateFormat('yyyy-MM-dd');
    final updated = HealthRecord(
      id: widget.record.id,
      date: formatter.format(_selectedDate),
      steps: int.parse(_stepsCtrl.text),
      calories: int.parse(_caloriesCtrl.text),
      water: int.parse(_waterCtrl.text),
    );

    await context.read<HealthRecordProvider>().updateRecord(updated);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record updated')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('yyyy-MM-dd');

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Health Record')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text('Date: ${formatter.format(_selectedDate)}'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _stepsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Steps Walked',
                  prefixIcon: Icon(Icons.directions_walk),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter steps';
                  if (int.tryParse(value) == null) return 'Enter a number';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _caloriesCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calories Burned',
                  prefixIcon: Icon(Icons.local_fire_department),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter calories';
                  if (int.tryParse(value) == null) return 'Enter a number';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _waterCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Water Intake (ml)',
                  prefixIcon: Icon(Icons.water_drop),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter water';
                  if (int.tryParse(value) == null) return 'Enter a number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Update Record'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
