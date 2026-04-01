import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import '../models/medicine_log.dart';
import '../services/report_service.dart';

class MonthlyReportScreen extends StatefulWidget {
  final Patient patient;

  const MonthlyReportScreen({Key? key, required this.patient}) : super(key: key);

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  final dbHelper = DatabaseHelper();
  late DateTime selectedDate;
  late Future<Map<String, dynamic>> reportData;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    _loadReport();
  }

  void _loadReport() {
    setState(() {
      reportData = _generateReportData();
    });
  }

  Future<Map<String, dynamic>> _generateReportData() async {
    final allMedicines = await dbHelper.getMedicinesForPatient(widget.patient.id!);
    final allLogs = await dbHelper.getLogsForPatientByMonth(
      widget.patient.id!,
      selectedDate.year,
      selectedDate.month,
    );

    // Filter logs to only those with existing medicines
    final logs = allLogs.where((log) => allMedicines.any((med) => med.id == log.medicineId)).toList();

    // Filter medicines to only those with logs in the selected month
    final medicines = allMedicines.where((med) => logs.any((log) => log.medicineId == med.id)).toList();

    int taken = logs.where((log) => log.status == 'taken').length;
    int missed = logs.where((log) => log.status == 'missed').length;
    int scheduled = logs.length;
    double adherence = scheduled > 0 ? (taken / scheduled) * 100 : 0;

    return {
      'medicines': medicines,
      'logs': logs,
      'totalScheduled': scheduled,
      'taken': taken,
      'missed': missed,
      'adherence': adherence,
    };
  }

  Future<void> _previousMonth() async {
    setState(() {
      selectedDate = DateTime(selectedDate.year, selectedDate.month - 1);
      _loadReport();
    });
  }

  Future<void> _nextMonth() async {
    setState(() {
      selectedDate = DateTime(selectedDate.year, selectedDate.month + 1);
      _loadReport();
    });
  }

  Future<void> _generatePDF() async {
    final data = await reportData;
    final medicines = data['medicines'] as List<Medicine>;
    final logs = data['logs'] as List<MedicineLog>;

    await ReportService.generateMonthlyReport(
      widget.patient,
      medicines,
      logs,
      selectedDate.year,
      selectedDate.month,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Report'),
        backgroundColor: Colors.blue.shade700,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _generatePDF,
            tooltip: 'Export PDF',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: reportData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data!;
          final medicines = data['medicines'] as List<Medicine>;
          final logs = data['logs'] as List<MedicineLog>;
          final totalScheduled = data['totalScheduled'] as int;
          final taken = data['taken'] as int;
          final missed = data['missed'] as int;
          final adherence = data['adherence'] as double;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Month Selector
                Container(
                  color: Colors.blue.shade50,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left),
                            onPressed: _previousMonth,
                          ),
                          Text(
                            DateFormat('MMMM yyyy').format(selectedDate),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right),
                            onPressed: _nextMonth,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Patient Info
                      Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.patient.name,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text('Dr. ${widget.patient.doctorName}', style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Statistics
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard('Total Scheduled', totalScheduled.toString(), Colors.blue),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildStatCard('Taken', taken.toString(), Colors.green),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildStatCard('Missed', missed.toString(), Colors.red),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Adherence
                      Card(
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              const Text('Medication Adherence', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: adherence / 100,
                                  minHeight: 30,
                                  backgroundColor: Colors.grey.shade300,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    adherence >= 80 ? Colors.green : adherence >= 50 ? Colors.orange : Colors.red,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${adherence.toStringAsFixed(1)}%',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Medicines
                      const Text('Medicines', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (medicines.isEmpty)
                        Text('No medicines for this period', style: TextStyle(color: Colors.grey.shade600))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: medicines.length,
                          itemBuilder: (context, index) {
                            final medicine = medicines[index];
                            return Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(color: Colors.grey.shade300),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(medicine.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text('Dosage: ${medicine.dosage}', style: const TextStyle(fontSize: 12)),
                                    Text('Instructions: ${medicine.instructions}', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 16),

                      // Logs
                      const Text('History', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      if (logs.isEmpty)
                        Text('No logs for this period', style: TextStyle(color: Colors.grey.shade600))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: logs.length,
                          itemBuilder: (context, index) {
                            final log = logs[index];
                            final medicine =
                                medicines.firstWhere((m) => m.id == log.medicineId, orElse: () => Medicine(patientId: widget.patient.id!, name: 'Unknown', dosage: '', instructions: '', times: [], createdAt: DateTime.now()));

                            return Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(color: Colors.grey.shade300),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(medicine.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                        Text(
                                          DateFormat('MMM dd, HH:mm').format(log.scheduledTime),
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: log.status == 'taken' ? Colors.green.shade100 : Colors.red.shade100,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        log.status == 'taken' ? '✓ Taken' : '✗ Missed',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: log.status == 'taken' ? Colors.green.shade700 : Colors.red.shade700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8))),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
