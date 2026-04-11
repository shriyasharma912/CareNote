import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'checkin_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final ageController = TextEditingController();
  final phoneController = TextEditingController();
  final weightController = TextEditingController();
  final heightController = TextEditingController();
  final emergency1Controller = TextEditingController();
  final emergency2Controller = TextEditingController();
  final medicalController = TextEditingController();
  final bloodController = TextEditingController();
  final allergyController = TextEditingController();
  final medicationController = TextEditingController();
  final doctorController = TextEditingController();

  // DATE PICKER FUNCTION
  Future<void> pickDate() async {

    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        dobController.text =
        "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
      });
    }
  }

  void goToNext() async {

    // 🚫 VALIDATION CHECKS
    if (nameController.text.isEmpty ||
        dobController.text.isEmpty ||
        ageController.text.isEmpty ||
        phoneController.text.isEmpty ||
        emergency1Controller.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    if (phoneController.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Phone number must be 10 digits")),
      );
      return;
    }

    if (emergency1Controller.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Emergency contact must be 10 digits")),
      );
      return;
    }

    // ✅ IF VALID → SAVE + NAVIGATE
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isFirstTime', false);

    await prefs.setString('name', nameController.text);
    await prefs.setString('dob', dobController.text);
    await prefs.setString('age', ageController.text);
    await prefs.setString('phone', phoneController.text);
    await prefs.setString('weight', weightController.text);
    await prefs.setString('height', heightController.text);
    await prefs.setString('emergency1', emergency1Controller.text);
    await prefs.setString('emergency2', emergency2Controller.text);
    await prefs.setString('medical', medicalController.text);
    await prefs.setString('blood', bloodController.text);
    await prefs.setString('allergies', allergyController.text);
    await prefs.setString('medication', medicationController.text);
    await prefs.setString('doctor', doctorController.text);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => CheckinScreen(
          name: nameController.text,
          dob: dobController.text,
          age: ageController.text,
          phone: phoneController.text,
          weight: weightController.text,
          height: heightController.text,
          emergency1: emergency1Controller.text,
          emergency2: emergency2Controller.text,
          medical: medicalController.text,
          blood: bloodController.text,
          allergies: allergyController.text,
          medication: medicationController.text,
          doctor: doctorController.text,
        ),
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller,
      {TextInputType type = TextInputType.text}) {

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("User Details"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            buildTextField("Full Name", nameController),

            // DOB DATE PICKER
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                controller: dobController,
                readOnly: true,
                onTap: pickDate,
                decoration: const InputDecoration(
                  labelText: "Date of Birth",
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
              ),
            ),

            buildTextField("Age", ageController,
                type: TextInputType.number),

            buildTextField("Phone Number", phoneController,
                type: TextInputType.phone),

            buildTextField("Weight (kg)", weightController,
                type: TextInputType.number),

            buildTextField("Height (cm)", heightController,
                type: TextInputType.number),

            buildTextField("Emergency Contact 1", emergency1Controller,
                type: TextInputType.phone),

            buildTextField("Emergency Contact 2", emergency2Controller,
                type: TextInputType.phone),

            buildTextField("Medical Conditions", medicalController),

            buildTextField("Blood Group", bloodController),

            buildTextField("Allergies", allergyController),

            buildTextField("Current Medication", medicationController),

            buildTextField("Primary Doctor", doctorController),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: goToNext,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 15),
              ),
              child: const Text(
                "Continue",
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}