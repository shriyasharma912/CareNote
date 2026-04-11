import 'package:flutter/material.dart';

class HelpAssistant extends StatefulWidget {
  const HelpAssistant({super.key});

  @override
  State<HelpAssistant> createState() => _HelpAssistantState();
}

class _HelpAssistantState extends State<HelpAssistant> {

  bool isOpen = false;

  final List<Map<String, String>> faq = [
    {
      "q": "How does SOS work?",
      "a": "If you don't check-in, CareNote sends your location to emergency contacts."
    },
    {
      "q": "What is 'I AM OK' button?",
      "a": "It resets the timer and confirms you're safe."
    },
    {
      "q": "Why allow location?",
      "a": "Location is needed to send your live position during emergencies."
    },
    {
      "q": "How to add contacts?",
      "a": "Go to Profile and add emergency contacts there."
    },
  ];

  List<Map<String, String>> chat = [];

  void sendMessage(String question, String answer) {
    setState(() {
      chat.add({"type": "user", "text": question});
      chat.add({"type": "bot", "text": answer});
    });
  }

  @override
  Widget build(BuildContext context) {

    return Stack(
      children: [

        /// 💬 Floating Button
        Positioned(
          bottom: 20,
          right: 20,
          child: FloatingActionButton(
            onPressed: () {
              setState(() {
                isOpen = !isOpen;
              });
            },
            child: const Icon(Icons.chat),
          ),
        ),

        /// 📦 Chat Box
        if (isOpen)
          Positioned(
            bottom: 80,
            right: 20,
            child: Material(
              elevation: 10,
              borderRadius: BorderRadius.circular(15),
              child: Container(
                width: 280,
                height: 350,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  children: [

                    /// Header
                    const Text(
                      "CareNote Help 💬",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const Divider(),

                    /// Chat area
                    Expanded(
                      child: ListView(
                        children: [

                          ...chat.map((msg) => Align(
                            alignment: msg["type"] == "user"
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: msg["type"] == "user"
                                    ? Colors.blue[200]
                                    : Colors.grey[300],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(msg["text"]!),
                            ),
                          )),

                        ],
                      ),
                    ),

                    const Divider(),

                    /// Quick Questions
                    SizedBox(
                      height: 80,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: faq.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton(
                            onPressed: () {
                              sendMessage(item["q"]!, item["a"]!);
                            },
                            child: Text(item["q"]!),
                          ),
                        )).toList(),
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}