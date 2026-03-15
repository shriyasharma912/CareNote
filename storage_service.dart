import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {

  static Future saveData(String key, dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(key, jsonEncode(data));
  }

  static Future getData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(key);

    if (data == null) return null;

    return jsonDecode(data);
  }

}