import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

// class AlarmScreen extends StatefulWidget {
//   @override
//   _AlarmScreenState createState() => _AlarmScreenState();
// }
class AlarmScreen extends StatefulWidget {
  final int medicineId;
  final String medicineName;
  final String dosage;
  final String instructions;

  const AlarmScreen({
    super.key,
    required this.medicineId,
    required this.medicineName,
    required this.dosage,
    required this.instructions,
  });

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}
class _AlarmScreenState extends State<AlarmScreen> {
  final AudioPlayer player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    startAlarm();
  }

  void startAlarm() async {
    await player.setReleaseMode(ReleaseMode.loop); // 🔁 LOOP
    await player.play(AssetSource('alarm.mp3'));
  }

  void stopAlarm() async {
    await player.stop();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "⏰ Take Your Medicine!",
              style: TextStyle(fontSize: 24, color: Colors.white),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: stopAlarm,
              child: Text("I Took It ✅"),
            ),
          ],
        ),
      ),
    );
  }
}