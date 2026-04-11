import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

class EmergencyService {

  static Future<void> sendSOS(
      String contact1,
      String contact2,
      ) async {

    if (contact1.isEmpty && contact2.isEmpty) {
      throw Exception("NO_CONTACTS");
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception("LOCATION_DENIED");
    }

    Position position = await Geolocator.getCurrentPosition();

    String link =
        "https://www.google.com/maps/search/?api=1&query=${position.latitude},${position.longitude}";

    String message =
        "🚨 CareNote Alert!\nUser may need help.\nLocation:\n$link";

    List<String> contacts = [contact1, contact2];

    for (String contact in contacts) {

      if (contact.trim().isEmpty) continue;

      String url =
          "sms:$contact?body=${Uri.encodeComponent(message)}";

      await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    }
  }
}