import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'profile_screen.dart';
import 'medicine_screen.dart';
import 'appointment_screen.dart';
import '../services/notification_service.dart';
import '../services/emergency_service.dart';

class CheckinScreen extends StatefulWidget {

  final String name;
  final String dob;
  final String age;
  final String phone;
  final String weight;
  final String height;
  final String emergency1;
  final String emergency2;
  final String medical;
  final String blood;
  final String allergies;
  final String medication;
  final String doctor;

  const CheckinScreen({
    super.key,
    required this.name,
    required this.dob,
    required this.age,
    required this.phone,
    required this.weight,
    required this.height,
    required this.emergency1,
    required this.emergency2,
    required this.medical,
    required this.blood,
    required this.allergies,
    required this.medication,
    required this.doctor,
  });

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {

  int remainingSeconds = 30;

  DateTime lastCheckIn = DateTime.now();

  Timer? timer;
  Timer? emergencyTimer;

  bool alertSent = false;
  bool sosSent = false;

  @override
  void initState() {
    super.initState();

    startTimer();

    emergencyTimer =
        Timer.periodic(const Duration(seconds: 1), (timer) {
          checkMissedCheckin();
          checkEmergency();
        });
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        if (!mounted) return;

        setState(() {
          remainingSeconds--;
        });
      }
    });
  }

  String formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    return "$hours h : $minutes m : $secs s";
  }

  void resetTimer() {

    if (!mounted) return;

    setState(() {
      remainingSeconds = 30;
      lastCheckIn = DateTime.now();
      alertSent = false;
      sosSent = false;
    });

  }

  void checkMissedCheckin() {

    if (!alertSent &&
        DateTime.now().difference(lastCheckIn).inSeconds >= 30) {

      NotificationService.notificationsPlugin.show(
        999,
        "CareNote Alert",
        "You have not checked in today.",
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'checkin_channel',
            'Checkin Alert',
          ),
        ),
      );

      alertSent = true;
    }
  }

  void checkEmergency() async {

    if (!sosSent &&
        DateTime.now().difference(lastCheckIn).inSeconds >= 30) {

      try {
        await EmergencyService.sendSOS(
          widget.emergency1,
          widget.emergency2,
        );
      } catch (e) {
        debugPrint("SOS failed: $e");
      }

      sosSent = true;

    }

  }
  @override
  void dispose() {
    timer?.cancel();
    emergencyTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Daily Check-In"),

        actions: [

          IconButton(
            icon: const Icon(Icons.medication),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MedicineScreen(),
                ),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AppointmentScreen(),
                ),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(
                    name: widget.name,
                    dob: widget.dob,
                    age: widget.age,
                    phone: widget.phone,
                    weight: widget.weight,
                    height: widget.height,
                    emergency1: widget.emergency1,
                    emergency2: widget.emergency2,
                    medical: widget.medical,
                    blood: widget.blood,
                    allergies: widget.allergies,
                    medication: widget.medication,
                    doctor: widget.doctor,
                  ),
                ),
              );
            },
          ),

        ],
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Text(
              "Next check-in in:",
              style: TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 20),

            Text(
              formatTime(remainingSeconds),
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 60),

            ElevatedButton(
              onPressed: resetTimer,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 20,
                ),
              ),
              child: const Text(
                "I AM OK",
                style: TextStyle(fontSize: 22),
              ),
            )

          ],
        ),
      ),
    );
  }
}