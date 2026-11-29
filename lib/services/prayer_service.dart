import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_times.dart';

class PrayerService {
  static const city = 'Jessore';
  static const country = 'Bangladesh';
  static const method = 1; // University of Islamic Sciences, Karachi

  Future<PrayerTimes> fetchToday() async {
    final now = DateTime.now();
    final url = Uri.https('api.aladhan.com', '/v1/timingsByCity/${now.day}-${now.month}-${now.year}', {
      'city': city, 'country': country, 'method': '$method',
    });
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        if (decoded['code'] == 200) return PrayerTimes.fromJson(decoded);
      }
    } catch (_) {
      // Network/API failure deliberately falls back to the bundled schedule.
    }
    return PrayerTimes.fallback();
  }
}
