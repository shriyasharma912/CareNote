import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyService {

  static Future<void> sendSOS(
      String contact1,
      String contact2,
      ) async {

    // check permission
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      print("Location permission denied");
      return;
    }

    // get live location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    double lat = position.latitude;
    double lng = position.longitude;

    String locationLink =
        "https://www.google.com/maps/search/?api=1&query=$lat,$lng";

    String message =
        "🚨 EMERGENCY ALERT!\n"
        "User might be in danger.\n"
        "Live Location:\n$locationLink";

    // create SMS link
    String smsUrl =
        "sms:$contact1,$contact2?body=${Uri.encodeComponent(message)}";

    Uri uri = Uri.parse(smsUrl);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}