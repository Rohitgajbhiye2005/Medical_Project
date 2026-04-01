import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'services/notification_service.dart';
import 'database/database_helper.dart';
import 'models/medicine_log.dart';
import 'screens/home_screen.dart';
import 'screens/alarm_screen.dart'; // 🔥 ADD THIS

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  await NotificationService().init(
    onResponse: (NotificationResponse response) async {
      final context = navigatorKey.currentContext;

      if (context != null && response.payload != null) {
        final parts = response.payload!.split(':');

        if (parts.length == 3 && parts[0] == 'medicine') {
          final medicineId = int.parse(parts[1]);
          final scheduledTime = DateTime.parse(parts[2]);

          final dbHelper = DatabaseHelper();

          // ✅ USER PRESSED "TAKEN"
          if (response.actionId == 'taken') {
            final logs = await dbHelper.getLogsForMedicine(medicineId);

            final existingLog = logs.firstWhere(
              (l) => l.scheduledTime.isAtSameMomentAs(scheduledTime),
              orElse: () => MedicineLog(
                medicineId: medicineId,
                patientId: 0,
                scheduledTime: scheduledTime,
                status: 'scheduled',
              ),
            );

            final updatedLog = MedicineLog(
              id: existingLog.id,
              medicineId: medicineId,
              patientId: existingLog.patientId,
              scheduledTime: scheduledTime,
              takenTime: DateTime.now(),
              status: 'taken',
            );

            if (existingLog.id != null) {
              await dbHelper.updateMedicineLog(updatedLog);
            } else {
              await dbHelper.insertMedicineLog(updatedLog);
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Medicine marked as taken')),
            );
          }

          // ✅ SNOOZE
          else if (response.actionId == 'snooze') {
            final snoozeTime = DateTime.now().add(const Duration(minutes: 5));

            await NotificationService().scheduleNotification(
              id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
              title: 'Medicine Reminder (Snoozed)',
              body: 'Take your medicine',
              scheduledTime: snoozeTime,
              payload: response.payload,
            );

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Reminder snoozed for 5 minutes')),
            );
          }

          // 🔥 MAIN ALARM TRIGGER (IMPORTANT)
          else {
            final medicine = await dbHelper.getMedicine(medicineId);

            if (medicine != null) {
              navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (_) => AlarmScreen(
                    medicineId: medicineId,
                    medicineName: medicine.name,
                    dosage: medicine.dosage,
                    instructions: medicine.instructions,
                  ),
                ),
              );
            }
          }
        }
      }
    },
  );

  runApp(MyApp(navigatorKey: navigatorKey));
}

class MyApp extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;

  const MyApp({super.key, required this.navigatorKey});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medical Assistant',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      navigatorKey: navigatorKey,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}