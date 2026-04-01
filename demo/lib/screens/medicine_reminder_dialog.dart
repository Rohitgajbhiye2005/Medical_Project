import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/medicine_log.dart';

class MedicineReminderDialog {
  static Future<void> show({
    required BuildContext context,
    required int medicineId,
    required int patientId,
    required String medicineName,
    required String dosage,
    required String instructions,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return _MedicineReminderDialogContent(
          medicineId: medicineId,
          patientId: patientId,
          medicineName: medicineName,
          dosage: dosage,
          instructions: instructions,
        );
      },
    );
  }
}

class _MedicineReminderDialogContent extends StatefulWidget {
  final int medicineId;
  final int patientId;
  final String medicineName;
  final String dosage;
  final String instructions;

  const _MedicineReminderDialogContent({
    Key? key,
    required this.medicineId,
    required this.patientId,
    required this.medicineName,
    required this.dosage,
    required this.instructions,
  }) : super(key: key);

  @override
  State<_MedicineReminderDialogContent> createState() => _MedicineReminderDialogContentState();
}

class _MedicineReminderDialogContentState extends State<_MedicineReminderDialogContent> {
  final dbHelper = DatabaseHelper();
  bool isLoading = false;

  Future<void> _markAsTaken() async {
    setState(() => isLoading = true);

    // Find and update the medicine log for today
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    // Get logs that match this medicine and today's date
    final logs = await dbHelper.getLogsForMedicine(widget.medicineId);
    final relevantLog = logs.firstWhere(
      (log) => log.scheduledTime.isAfter(startOfDay) && log.scheduledTime.isBefore(endOfDay) && log.status == 'scheduled',
      orElse: () => MedicineLog(
        medicineId: widget.medicineId,
        patientId: widget.patientId,
        scheduledTime: now,
        status: 'scheduled',
      ),
    );

    final updatedLog = MedicineLog(
      id: relevantLog.id,
      medicineId: relevantLog.medicineId,
      patientId: relevantLog.patientId,
      scheduledTime: relevantLog.scheduledTime,
      takenTime: now,
      status: 'taken',
    );

    if (relevantLog.id != null) {
      await dbHelper.updateMedicineLog(updatedLog);
    } else {
      await dbHelper.insertMedicineLog(updatedLog);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Medicine marked as taken ✓')),
    );
    Navigator.pop(context);
  }

  Future<void> _markAsMissed() async {
    setState(() => isLoading = true);

    // Find and update the medicine log for today
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    // Get logs that match this medicine and today's date
    final logs = await dbHelper.getLogsForMedicine(widget.medicineId);
    final relevantLog = logs.firstWhere(
      (log) => log.scheduledTime.isAfter(startOfDay) && log.scheduledTime.isBefore(endOfDay) && log.status == 'scheduled',
      orElse: () => MedicineLog(
        medicineId: widget.medicineId,
        patientId: widget.patientId,
        scheduledTime: now,
        status: 'scheduled',
      ),
    );

    final updatedLog = MedicineLog(
      id: relevantLog.id,
      medicineId: relevantLog.medicineId,
      patientId: relevantLog.patientId,
      scheduledTime: relevantLog.scheduledTime,
      status: 'missed',
    );

    if (relevantLog.id != null) {
      await dbHelper.updateMedicineLog(updatedLog);
    } else {
      await dbHelper.insertMedicineLog(updatedLog);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Medicine marked as missed')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Take Medicine?', style: TextStyle(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.medicineName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Dosage: ${widget.dosage}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Instructions: ${widget.instructions}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Time: ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: isLoading
          ? [
              const Center(
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            ]
          : [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Remind Later'),
              ),
              TextButton(
                onPressed: _markAsMissed,
                child: Text('Missed', style: TextStyle(color: Colors.red.shade600)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                ),
                onPressed: _markAsTaken,
                child: const Text('Taken', style: TextStyle(color: Colors.white)),
              ),
            ],
    );
  }
}
