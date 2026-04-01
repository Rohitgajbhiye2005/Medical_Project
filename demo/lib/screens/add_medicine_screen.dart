import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import '../models/medicine_log.dart';
import '../services/notification_service.dart';

class AddMedicineScreen extends StatefulWidget {
  final Patient patient;

  const AddMedicineScreen({Key? key, required this.patient}) : super(key: key);

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final dbHelper = DatabaseHelper();
  final notificationService = NotificationService();

  final nameController = TextEditingController();
  final dosageController = TextEditingController();
  final instructionsController = TextEditingController();
  final durationController = TextEditingController(text: '30'); // Default 30 days

  List<String> selectedTimes = [];

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    instructionsController.dispose();
    durationController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final now = TimeOfDay.now();
    final initialTime = TimeOfDay(hour: (now.hour + 1) % 24, minute: now.minute);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (picked != null) {
      final timeString = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (!selectedTimes.contains(timeString)) {
          selectedTimes.add(timeString);
          selectedTimes.sort();
        }
      });
    }
  }

  void _removeTime(String time) {
    setState(() {
      selectedTimes.remove(time);
    });
  }

  Future<void> _scheduleNotifications(Medicine medicine) async {
    final today = DateTime.now();
    for (int i = 0; i < medicine.durationDays; i++) {
      final date = today.add(Duration(days: i));
      for (String time in medicine.times) {
        final parts = time.split(':');
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final scheduledTime = DateTime(date.year, date.month, date.day, hour, minute);

        if (scheduledTime.isAfter(DateTime.now())) {
          final notificationId = (medicine.id! % 1000) * 10000 + i * 100 + selectedTimes.indexOf(time);
          
          // Create medicine log
          final log = MedicineLog(
            medicineId: medicine.id!,
            patientId: widget.patient.id!,
            scheduledTime: scheduledTime,
            status: 'scheduled',
          );
          await dbHelper.insertMedicineLog(log);

          // Schedule notification
          await notificationService.scheduleNotification(
            id: notificationId,
            title: 'Medicine Reminder',
            body: 'Take ${medicine.name} tablet\nDosage: ${medicine.dosage}\nInstructions: ${medicine.instructions}',
            scheduledTime: scheduledTime,
            payload: 'medicine:${medicine.id}:${scheduledTime.toIso8601String()}',
          );
        } else {
          print('Skipping past notification for ${medicine.name} at $scheduledTime');
        }
      }
    }
  }

  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one time')),
      );
      return;
    }

    try {
      final medicine = Medicine(
        patientId: widget.patient.id!,
        name: nameController.text,
        dosage: dosageController.text,
        instructions: instructionsController.text,
        times: selectedTimes,
        durationDays: int.tryParse(durationController.text) ?? 30,
        createdAt: DateTime.now(),
      );

      final medicineId = await dbHelper.insertMedicine(medicine);
      
      // Create medicine with id for scheduling notifications
      final medicineWithId = Medicine(
        id: medicineId,
        patientId: medicine.patientId,
        name: medicine.name,
        dosage: medicine.dosage,
        instructions: medicine.instructions,
        times: medicine.times,
        durationDays: medicine.durationDays,
        createdAt: medicine.createdAt,
      );

      // Try to schedule notifications, but don't fail if it doesn't work
      try {
        await _scheduleNotifications(medicineWithId);
      } catch (e) {
        // Show warning but continue
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Medicine saved, but notifications may not work. Please check alarm permissions in settings.'),
            duration: Duration(seconds: 5),
          ),
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving medicine: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Medicine'),
        backgroundColor: Colors.blue.shade700,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Patient: ${widget.patient.name}',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 16),

              // Medicine Name
              _buildLabel('Medicine Name'),
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: 'e.g., Aspirin',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter medicine name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Dosage
              _buildLabel('Dosage'),
              TextFormField(
                controller: dosageController,
                decoration: InputDecoration(
                  hintText: 'e.g., 1 pill, half pill, 5ml',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter dosage';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Instructions
              _buildLabel('Instructions'),
              TextFormField(
                controller: instructionsController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'e.g., After lunch, Before sleep',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter instructions';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Duration
              _buildLabel('Duration (days)'),
              TextFormField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'e.g., 30',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter duration in days';
                  }
                  final days = int.tryParse(value);
                  if (days == null || days <= 0) {
                    return 'Please enter a valid number of days';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Times
              _buildLabel('Times per day'),
              const SizedBox(height: 8),
              if (selectedTimes.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: selectedTimes
                      .map((time) => Chip(
                            label: Text(time),
                            onDeleted: () => _removeTime(time),
                            backgroundColor: Colors.blue.shade100,
                          ))
                      .toList(),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.blue.shade700),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _selectTime,
                  icon: const Icon(Icons.access_time),
                  label: const Text('Add Time'),
                ),
              ),
              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _saveMedicine,
                  child: const Text(
                    'Save Medicine',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    );
  }
}
