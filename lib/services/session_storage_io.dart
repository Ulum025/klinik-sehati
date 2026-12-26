import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan sesi untuk Android/iOS/Desktop (persisten via SharedPreferences).
Future<String?> readTabSession(String key) async {
  final prefs = await SharedPreferences.getInstance();
  final val = prefs.getString(key);
  if (val == null || val.isEmpty) return null;
  return val;
}

Future<void> writeTabSession(String key, String? value) async {
  final prefs = await SharedPreferences.getInstance();
  if (value == null || value.isEmpty) {
    await prefs.remove(key);
  } else {
    await prefs.setString(key, value);
  }
}
