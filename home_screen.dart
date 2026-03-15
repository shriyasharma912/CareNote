import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CareNote Dashboard"),
      ),
      body: const Center(
        child: Text(
          "Welcome to CareNote ❤️",
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}