import 'package:flutter/material.dart';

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

            Text("Name: ${widget.name}"),
            Text("Date of Birth: ${widget.dob}"),
            Text("Age: ${widget.age}"),
            Text("Phone: ${widget.phone}"),
            const Divider(),

            Text("Weight: ${widget.weight} kg"),
            Text("Height: ${widget.height} cm"),
            const Divider(),

            Text("Emergency Contact 1: ${widget.emergency1}"),
            Text("Emergency Contact 2: ${widget.emergency2}"),

            const Divider(),

            Text("Medical Conditions: ${widget.medical}"),
            const Divider(),

            Text("Blood Group: ${widget.blood}"),
            Text("Allergies: ${widget.allergies}"),
            Text("Current Medication: ${widget.medication}"),
            Text("Primary Doctor: ${widget.doctor}"),
          ],
        ),
      ),
    );
  }
  Widget item(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text("$label : $value",
          style: const TextStyle(fontSize: 18)),
    );
  }

  void openEditDialog() {

    TextEditingController nameController =
    TextEditingController(text: widget.name);

    TextEditingController phoneController =
    TextEditingController(text: widget.phone);

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(
          title: const Text("Edit Profile"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name"),
              ),

              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: "Phone"),
              ),

            ],
          ),

          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {

                setState(() {});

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
            onPressed: () {
              openEditDialog();
            },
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