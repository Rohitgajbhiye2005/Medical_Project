import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/patient.dart';
import '../models/medicine.dart';
import '../models/medicine_log.dart';

class ReportService {
  static Future<void> generateMonthlyReport(
    Patient patient,
    List<Medicine> medicines,
    List<MedicineLog> logs,
    int year,
    int month,
  ) async {
    final pdf = pw.Document();

    // Calculate statistics
    int totalScheduled = logs.length;
    int taken = logs.where((log) => log.status == 'taken').length;
    int missed = logs.where((log) => log.status == 'missed').length;
    double adherencePercentage = totalScheduled > 0 ? (taken / totalScheduled) * 100 : 0;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          // Header
          pw.Center(
            child: pw.Text(
              'Monthly Medication Report',
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 20),

          // Patient info
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(),
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Patient Information', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text('Name: ${patient.name}'),
                pw.Text('Age: ${patient.age}'),
                if (patient.gender != null) pw.Text('Gender: ${patient.gender}'),
                pw.Text('Doctor: ${patient.doctorName}'),
                if (patient.diagnosis != null) pw.Text('Diagnosis: ${patient.diagnosis}'),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Statistics
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(),
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Report Period: ${_getMonthName(month)} $year',
                    style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text('Total Scheduled Doses: $totalScheduled'),
                pw.Text('Doses Taken: $taken'),
                pw.Text('Doses Missed: $missed'),
                pw.Text('Adherence: ${adherencePercentage.toStringAsFixed(1)}%'),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Medicines table
          if (medicines.isNotEmpty) ...[
            pw.Text('Medicines', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['Medicine', 'Dosage', 'Instructions', 'Times'],
              data: medicines
                  .map((med) => [
                        med.name,
                        med.dosage,
                        med.instructions,
                        med.times.join(', '),
                      ])
                  .toList(),
              border: pw.TableBorder.all(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignment: pw.Alignment.centerLeft,
            ),
            pw.SizedBox(height: 20),
          ],

          // Log table
          pw.Text('Medication History', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          if (logs.isNotEmpty)
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Time', 'Medicine', 'Status', 'Taken At'],
              data: logs
                  .map((log) {
                    final medicine = medicines.firstWhere((m) => m.id == log.medicineId, orElse: () => Medicine(patientId: patient.id!, name: 'N/A', dosage: '', instructions: '', times: [], createdAt: DateTime.now()));
                    return [
                      _formatDate(log.scheduledTime),
                      _formatTime(log.scheduledTime),
                      medicine.name,
                      log.status.toUpperCase(),
                      log.takenTime != null ? _formatTime(log.takenTime!) : '-',
                    ];
                  })
                  .toList(),
              border: pw.TableBorder.all(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellAlignment: pw.Alignment.centerLeft,
            )
          else
            pw.Text('No medication logs for this period.'),

          pw.SizedBox(height: 30),
          pw.Divider(),
          pw.SizedBox(height: 10),
          pw.Center(
            child: pw.Text(
              'Generated on ${DateTime.now().toString().split('.')[0]}',
              style: const pw.TextStyle(fontSize: 8),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static String _formatDate(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }

  static String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  static String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}
