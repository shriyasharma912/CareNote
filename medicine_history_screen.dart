import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class MedicineHistoryScreen extends StatefulWidget {

  final List<Map<String,String>> history;

  const MedicineHistoryScreen({
    super.key,
    required this.history,
  });

  @override
  State<MedicineHistoryScreen> createState() => _MedicineHistoryScreenState();
}

class _MedicineHistoryScreenState extends State<MedicineHistoryScreen> {

  List<Map<String,String>> history = [];

  @override
  void initState() {
    super.initState();

    // first load passed history
    history = widget.history;

    // then load saved history
    loadHistory();
  }

  void loadHistory() async {

    var data = await StorageService.getData("medicineHistory");

    if (data != null) {
      setState(() {
        history = List<Map<String, String>>.from(
          data.map((e) => Map<String, String>.from(e)),
        );
      });
    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Medicine History"),
      ),

      body: history.isEmpty
          ? const Center(
        child: Text(
          "No medicine history yet",
          style: TextStyle(fontSize: 18),
        ),
      )
          : ListView.builder(
        itemCount: history.length,
        itemBuilder: (context, index) {

          return ListTile(
            leading: const Icon(Icons.history),

            title: Text(history[index]["name"]!),

            subtitle: Text(
              "${history[index]["date"]} • ${history[index]["status"]}",
            ),
          );
        },
      ),
    );
  }
}