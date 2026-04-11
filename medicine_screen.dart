import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import 'medicine_history_screen.dart';
import '../services/storage_service.dart';

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({super.key});

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen> {

  List<Map<String, String>> medicines = [];
  List<Map<String, String>> medicineHistory = [];

  // ✅ load saved medicines + history
  @override
  void initState() {
    super.initState();
    loadMedicines();
    loadMedicineHistory(); // NEW
  }

  void loadMedicines() async {

    var data = await StorageService.getData("medicines");

    if (data != null) {
      setState(() {
        medicines = List<Map<String, String>>.from(
          data.map((e) => Map<String, String>.from(e)),
        );
      });
    }

  }

  // NEW
  void loadMedicineHistory() async {

    var data = await StorageService.getData("medicineHistory");

    if (data != null) {
      setState(() {
        medicineHistory = List<Map<String, String>>.from(
          data.map((e) => Map<String, String>.from(e)),
        );
      });
    }

  }

  void addMedicine(String name, String time) {

    setState(() {
      medicines.add({
        "name": name,
        "time": time,
      });
    });

    StorageService.saveData("medicines", medicines);
  }

  void editMedicine(int index) {

    TextEditingController nameController =
    TextEditingController(text: medicines[index]["name"]);

    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(

          title: const Text("Edit Medicine"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Medicine Name",
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                child: const Text("Select Time"),
                onPressed: () async {

                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );

                  if (picked != null) {
                    selectedTime = picked;
                  }
                },
              ),

            ],
          ),

          actions: [

            TextButton(
              child: const Text("Cancel"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),

            ElevatedButton(
              child: const Text("Save"),
              onPressed: () {

                setState(() {
                  medicines[index] = {
                    "name": nameController.text,
                    "time": selectedTime.format(context),
                  };
                });

                StorageService.saveData("medicines", medicines);

                Navigator.pop(context);
              },
            )

          ],
        );
      },
    );
  }

  void openAddMedicineDialog() {

    TextEditingController nameController = TextEditingController();
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(

          title: const Text("Add Medicine"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Medicine Name",
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                child: const Text("Select Time"),
                onPressed: () async {

                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );

                  if (picked != null) {
                    selectedTime = picked;
                  }

                },
              ),
            ],
          ),

          actions: [

            TextButton(
              child: const Text("Cancel"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),

            ElevatedButton(
              child: const Text("Save"),
              onPressed: () {

                addMedicine(
                  nameController.text,
                  selectedTime.format(context),
                );

                NotificationService.scheduleMedicineReminder(
                  medicines.length,
                  nameController.text,
                  selectedTime,
                );

                NotificationService.scheduleMissedMedicineAlert(
                  medicines.length,
                  nameController.text,
                  selectedTime,
                );

                Navigator.pop(context);
              },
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
        title: const Text("Medicine Reminder"),
        actions: [

          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MedicineHistoryScreen(history: medicineHistory),
                ),
              );

            },
          ),

        ],
      ),

      body: medicines.isEmpty
          ? const Center(
        child: Text(
          "No medicines added",
          style: TextStyle(fontSize: 18),
        ),
      )
          : ListView.builder(
        itemCount: medicines.length,
        itemBuilder: (context, index) {

          return ListTile(
            leading: const Icon(Icons.medication),

            title: Text(medicines[index]["name"]!),

            subtitle: Text("Time: ${medicines[index]["time"]}"),

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [

                IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  onPressed: () {

                    setState(() {
                      medicineHistory.add({
                        "name": medicines[index]["name"]!,
                        "date": DateTime.now()
                            .toString()
                            .substring(0,10),
                        "status": "Taken",
                      });
                    });

                    // NEW
                    StorageService.saveData(
                        "medicineHistory",
                        medicineHistory);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Medicine marked as taken"),
                      ),
                    );
                  },
                ),

                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    editMedicine(index);
                  },
                ),

                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {

                    setState(() {
                      medicines.removeAt(index);
                    });

                    StorageService.saveData("medicines", medicines);

                  },
                ),

              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: openAddMedicineDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}