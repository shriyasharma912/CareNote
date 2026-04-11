import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {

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

  const ProfileScreen({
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
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  late String name, dob, age, phone, weight, height;
  late String emergency1, emergency2, medical, blood, allergies, medication, doctor;

  @override
  void initState() {
    super.initState();

    name = widget.name;
    dob = widget.dob;
    age = widget.age;
    phone = widget.phone;
    weight = widget.weight;
    height = widget.height;
    emergency1 = widget.emergency1;
    emergency2 = widget.emergency2;
    medical = widget.medical;
    blood = widget.blood;
    allergies = widget.allergies;
    medication = widget.medication;
    doctor = widget.doctor;
  }

  // 🔥 SET CHECK-IN TIME
  void openTimeDialog() async {
    TextEditingController controller = TextEditingController();

    final prefs = await SharedPreferences.getInstance();
    int current = prefs.getInt('savedTime') ?? 0;

    if (current != 0) {
      controller.text = (current ~/ 3600).toString();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Set Check-in Time"),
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

              await prefs.setInt('savedTime', hours * 3600);
              await prefs.setBool('isTimeSet', true);

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("✅ Check-in set to $hours hours"),
                ),
              );

              setState(() {});
            },
            child: const Text("Save"),
          ),

        ],
      ),
    );
  }

  Widget profileCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Medical Profile",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Text("Name: $name"),
            Text("Date of Birth: $dob"),
            Text("Age: $age"),
            Text("Phone: $phone"),
            const Divider(),

            Text("Weight: $weight kg"),
            Text("Height: $height cm"),
            const Divider(),

            Text("Emergency Contact 1: $emergency1"),
            Text("Emergency Contact 2: $emergency2"),

            const Divider(),

            Text("Medical Conditions: $medical"),
            const Divider(),

            Text("Blood Group: $blood"),
            Text("Allergies: $allergies"),
            Text("Current Medication: $medication"),
            Text("Primary Doctor: $doctor"),

            // 🔥 CHECK-IN SECTION
            const SizedBox(height: 20),

            FutureBuilder<int>(
              future: SharedPreferences.getInstance()
                  .then((prefs) => prefs.getInt('savedTime') ?? 0),
              builder: (context, snapshot) {

                int seconds = snapshot.data ?? 0;

                String text = seconds == 0
                    ? "Not set"
                    : "${seconds ~/ 3600} hours";

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      "Check-in Interval: $text",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: openTimeDialog,
                      child: const Text("Set Check-in Time"),
                    ),

                  ],
                );
              },
            ),

          ],
        ),
      ),
    );
  }

  void openEditDialog() {

    final nameController = TextEditingController(text: name);
    final dobController = TextEditingController(text: dob);
    final ageController = TextEditingController(text: age);
    final phoneController = TextEditingController(text: phone);
    final weightController = TextEditingController(text: weight);
    final heightController = TextEditingController(text: height);
    final emergency1Controller = TextEditingController(text: emergency1);
    final emergency2Controller = TextEditingController(text: emergency2);
    final medicalController = TextEditingController(text: medical);
    final bloodController = TextEditingController(text: blood);
    final allergyController = TextEditingController(text: allergies);
    final medicationController = TextEditingController(text: medication);
    final doctorController = TextEditingController(text: doctor);

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(
          title: const Text("Edit Profile"),

          content: SingleChildScrollView(
            child: Column(
              children: [

                TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
                TextField(controller: dobController, decoration: const InputDecoration(labelText: "DOB")),
                TextField(controller: ageController, decoration: const InputDecoration(labelText: "Age")),
                TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone")),
                TextField(controller: weightController, decoration: const InputDecoration(labelText: "Weight")),
                TextField(controller: heightController, decoration: const InputDecoration(labelText: "Height")),
                TextField(controller: emergency1Controller, decoration: const InputDecoration(labelText: "Emergency 1")),
                TextField(controller: emergency2Controller, decoration: const InputDecoration(labelText: "Emergency 2")),
                TextField(controller: medicalController, decoration: const InputDecoration(labelText: "Medical")),
                TextField(controller: bloodController, decoration: const InputDecoration(labelText: "Blood Group")),
                TextField(controller: allergyController, decoration: const InputDecoration(labelText: "Allergies")),
                TextField(controller: medicationController, decoration: const InputDecoration(labelText: "Medication")),
                TextField(controller: doctorController, decoration: const InputDecoration(labelText: "Doctor")),

              ],
            ),
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {

                final prefs = await SharedPreferences.getInstance();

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

                setState(() {
                  name = nameController.text;
                  dob = dobController.text;
                  age = ageController.text;
                  phone = phoneController.text;
                  weight = weightController.text;
                  height = heightController.text;
                  emergency1 = emergency1Controller.text;
                  emergency2 = emergency2Controller.text;
                  medical = medicalController.text;
                  blood = bloodController.text;
                  allergies = allergyController.text;
                  medication = medicationController.text;
                  doctor = doctorController.text;
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Profile Updated")),
                );
              },
              child: const Text("Save"),
            )

          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        actions: [

          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: openEditDialog,
          ),

        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: profileCard(),
      ),
    );
  }
}