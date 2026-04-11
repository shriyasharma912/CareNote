import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {

  List<Map<String,String>> appointments = [];

  // ✅ NEW — load saved appointments
  @override
  void initState() {
    super.initState();
    loadAppointments();
  }

  void loadAppointments() async {

    var data = await StorageService.getData("appointments");

    if (data != null) {
      setState(() {
        appointments = List<Map<String, String>>.from(
          data.map((e) => Map<String, String>.from(e)),
        );
      });
    }

  }

  void addAppointment(String doctor, String date, String time) {
    setState(() {
      appointments.add({
        "doctor": doctor,
        "date": date,
        "time": time
      });
    });

    StorageService.saveData("appointments", appointments);
  }

  void editAppointment(int index) {

    TextEditingController doctorController =
    TextEditingController(text: appointments[index]["doctor"]);

    TextEditingController dateController =
    TextEditingController(text: appointments[index]["date"]);

    TextEditingController timeController =
    TextEditingController(text: appointments[index]["time"]);

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(

          title: const Text("Edit Appointment"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: doctorController,
                decoration: const InputDecoration(
                  labelText: "Doctor / Hospital",
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Date",
                ),
                onTap: () async {

                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );

                  if (picked != null) {
                    dateController.text =
                    "${picked.day}/${picked.month}/${picked.year}";
                  }

                },
              ),

              const SizedBox(height: 10),

              TextField(
                controller: timeController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Time",
                ),
                onTap: () async {

                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );

                  if (picked != null) {
                    timeController.text = picked.format(context);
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
                  appointments[index] = {
                    "doctor": doctorController.text,
                    "date": dateController.text,
                    "time": timeController.text,
                  };
                });

                // ✅ NEW — save edited appointment
                StorageService.saveData("appointments", appointments);

                Navigator.pop(context);

              },
            )

          ],
        );
      },
    );
  }

  void openAddAppointmentDialog() {

    TextEditingController doctorController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    TextEditingController timeController = TextEditingController();

    DateTime? selectedDate;
    TimeOfDay? selectedTime;

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(

          title: const Text("Add Appointment"),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              TextField(
                controller: doctorController,
                decoration: const InputDecoration(
                  labelText: "Doctor / Hospital",
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Date",
                ),
                onTap: () async {

                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );

                  if (picked != null) {

                    selectedDate = picked;

                    dateController.text =
                    "${picked.day}/${picked.month}/${picked.year}";
                  }

                },
              ),

              const SizedBox(height: 10),

              TextField(
                controller: timeController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Time",
                ),
                onTap: () async {

                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );

                  if (picked != null) {

                    selectedTime = picked;

                    timeController.text = picked.format(context);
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

                addAppointment(
                  doctorController.text,
                  dateController.text,
                  timeController.text,
                );

                if (selectedDate != null && selectedTime != null) {

                  DateTime appointmentDateTime = DateTime(
                    selectedDate!.year,
                    selectedDate!.month,
                    selectedDate!.day,
                    selectedTime!.hour,
                    selectedTime!.minute,
                  );

                  NotificationService.scheduleAppointmentReminder(
                    appointments.length,
                    doctorController.text,
                    appointmentDateTime,
                  );

                }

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
        title: const Text("Appointments"),
      ),

      body: ListView.builder(
        itemCount: appointments.length,
        itemBuilder: (context,index){

          return ListTile(
            leading: const Icon(Icons.calendar_today),

            title: Text(appointments[index]["doctor"]!),

            subtitle: Text(
              "${appointments[index]["date"]} at ${appointments[index]["time"]}",
            ),

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [

                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    editAppointment(index);
                  },
                ),

                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {

                    setState(() {
                      appointments.removeAt(index);
                    });

                    // ✅ NEW — save after delete
                    StorageService.saveData("appointments", appointments);

                  },
                ),

              ],
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: (){
          openAddAppointmentDialog();
        },
      ),
    );
  }
}