import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';

import 'profile_screen.dart';
import 'medicine_screen.dart';
import 'appointment_screen.dart';
import '../services/notification_service.dart';
import '../services/emergency_service.dart';
import '../widgets/help_assistant.dart';
import '../services/smart_service.dart'; // 🧠 NEW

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
  int savedSeconds = 30;
  DateTime lastCheckIn = DateTime.now();

  Timer? timer;
  Timer? emergencyTimer;

  bool alertSent = false;
  bool sosSent = false;
  bool cancelSOS = false;

  String name = "";
  String dob = "";
  String age = "";
  String phone = "";
  String weight = "";
  String height = "";
  String emergency1 = "";
  String emergency2 = "";
  String medical = "";
  String blood = "";
  String allergies = "";
  String medication = "";
  String doctor = "";

  @override
  void initState() {
    super.initState();

    loadUserData();
    startTimer();

    // 🧠 SHOW SMART SUGGESTION
    checkIfTimeAlreadySet();

    emergencyTimer =
        Timer.periodic(const Duration(seconds: 1), (timer) {
          checkMissedCheckin();
          checkEmergency();
        });

    Future.microtask(() async {
      await NotificationService.notificationsPlugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    });
  }
  Future<void> checkIfTimeAlreadySet() async {
    final prefs = await SharedPreferences.getInstance();

    bool isTimeSet = prefs.getBool('isTimeSet') ?? false;

    if (!isTimeSet) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) showSuggestionDialog();
      });
    }
  }

  void showSuggestionDialog() {

    int suggestedTime = SmartService.getSuggestedTime(medical);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Smart Suggestion 🧠"),
        content: Text(
          "Based on your condition ($medical), we suggest a check-in every ${suggestedTime ~/ 3600} hours.",
        ),
        actions: [

          // ✏️ CUSTOMIZE BUTTON
          TextButton(
            onPressed: () {
              Navigator.pop(context);

              showDialog(
                context: context,
                builder: (context) {
                  TextEditingController controller =
                  TextEditingController();

                  return AlertDialog(
                    title: const Text("Set Custom Time (hours)"),
                    content: TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: "Enter hours (e.g. 24)",
                      ),
                    ),
                    actions: [

                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel"),
                      ),

                      ElevatedButton(
                        onPressed: () async {
                          int hours = int.tryParse(controller.text) ?? 24;

                          int newTime = hours * 3600; // 🔥 convert to seconds

                          final prefs = await SharedPreferences.getInstance();

                          await prefs.setBool('isTimeSet', true);
                          await prefs.setInt('savedTime', newTime); // ✅ save custom time

                          setState(() {
                            remainingSeconds = newTime; // ✅ use custom time
                            lastCheckIn = DateTime.now();
                            alertSent = false;
                            sosSent = false;
                          });

                          timer?.cancel();
                          startTimer();

                          Navigator.pop(context);
                        },
                        child: const Text("Set"),
                      ),

                    ],
                  );
                },
              );
            },
            child: const Text("Customize"),
          ),

          // ✅ USE SUGGESTION
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();

              await prefs.setBool('isTimeSet', true);
              await prefs.setInt('savedTime', suggestedTime);

              setState(() {
                savedSeconds = suggestedTime;
                remainingSeconds = suggestedTime;
                lastCheckIn = DateTime.now();
                alertSent = false;
                sosSent = false;
              });

              timer?.cancel();
              startTimer();

              Navigator.pop(context);
            },
            child: const Text("Use This"),
          ),

        ],
      ),
    );
  }
  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      savedSeconds = prefs.getInt('savedTime') ?? 30;
      remainingSeconds = savedSeconds;

      name = prefs.getString('name') ?? widget.name;
      dob = prefs.getString('dob') ?? widget.dob;
      age = prefs.getString('age') ?? widget.age;
      phone = prefs.getString('phone') ?? widget.phone;
      weight = prefs.getString('weight') ?? widget.weight;
      height = prefs.getString('height') ?? widget.height;
      emergency1 = prefs.getString('emergency1') ?? widget.emergency1;
      emergency2 = prefs.getString('emergency2') ?? widget.emergency2;
      medical = prefs.getString('medical') ?? widget.medical;
      blood = prefs.getString('blood') ?? widget.blood;
      allergies = prefs.getString('allergies') ?? widget.allergies;
      medication = prefs.getString('medication') ?? widget.medication;
      doctor = prefs.getString('doctor') ?? widget.doctor;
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
      remainingSeconds = savedSeconds; // ✅ FIXED
      lastCheckIn = DateTime.now();
      alertSent = false;
      sosSent = false;
      cancelSOS = true;
    });

    timer?.cancel();
    startTimer();

    Future.delayed(const Duration(seconds: 1), () {
      cancelSOS = false;
    });
  }

  void checkMissedCheckin() {

    if (!alertSent &&
        DateTime.now().difference(lastCheckIn).inSeconds >= 30) {

      NotificationService.notificationsPlugin.show(
        999,
        "CareNote Check-in 💙",
        "Hey, just checking in. Tap 'I AM OK' within 15 seconds to cancel SOS.",
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'checkin_channel',
            'Check-in Alerts',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );

      alertSent = true;

      Future.delayed(const Duration(seconds: 15), () {
        if (!sosSent && !cancelSOS) {
          checkEmergency();
        }
      });
    }
  }

  void checkEmergency() async {

    if (sosSent) return;

    if (DateTime.now().difference(lastCheckIn).inSeconds >= 45) {

      try {
        await EmergencyService.sendSOS(
          emergency1,
          emergency2,
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("🚨 SOS Sent to Emergency Contacts"),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );

      } catch (e) {

        if (!mounted) return;

        if (e.toString().contains("NO_CONTACTS")) {

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("No Contacts"),
              content: const Text(
                "Please add emergency contacts in your profile.",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK"),
                ),
              ],
            ),
          );

        } else if (e.toString().contains("LOCATION_DENIED")) {

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Permission Required"),
              content: const Text(
                "Location permission is required to send emergency alerts.",
              ),
              actions: [

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),

                TextButton(
                  onPressed: () {
                    Geolocator.openAppSettings();
                  },
                  child: const Text("Open Settings"),
                ),

              ],
            ),
          );

        } else {
          debugPrint("SOS failed: $e");
        }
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
            onPressed: () async {

              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(
                    name: name,
                    dob: dob,
                    age: age,
                    phone: phone,
                    weight: weight,
                    height: height,
                    emergency1: emergency1,
                    emergency2: emergency2,
                    medical: medical,
                    blood: blood,
                    allergies: allergies,
                    medication: medication,
                    doctor: doctor,
                  ),
                ),
              );

              loadUserData();
            },
          ),

        ],
      ),

      body: Stack(
        children: [

          Center(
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

          const HelpAssistant(),

        ],
      ),
    );
  }
}