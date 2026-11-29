class PrayerTimes {
  final Map<String, String> times;
  final String hijriDate;
  final DateTime fetchedAt;
  const PrayerTimes({required this.times, required this.hijriDate, required this.fetchedAt});

  factory PrayerTimes.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final raw = Map<String, dynamic>.from(data['timings'] as Map);
    final hijri = data['date']['hijri'];
    final month = hijri['month']['en'] ?? '';
    return PrayerTimes(
      times: raw.map((k, v) => MapEntry(k, v.toString().split(' ').first)),
      hijriDate: '${hijri['day']} $month ${hijri['year']}',
      fetchedAt: DateTime.now(),
    );
  }

  factory PrayerTimes.fallback() => PrayerTimes(
    times: const {'Fajr':'05:02','Sunrise':'06:19','Dhuhr':'11:58','Asr':'15:18','Maghrib':'17:15','Isha':'18:32'},
    hijriDate: '১৪ জুমাদাল আখিরাহ ১৪৪৮',
    fetchedAt: DateTime.now(),
  );
}
