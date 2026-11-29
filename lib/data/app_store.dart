import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class PrayerSlot {
  final String name;
  final DateTime start;
  final DateTime end;
  final IconData icon;

  const PrayerSlot({
    required this.name,
    required this.start,
    required this.end,
    required this.icon,
  });
}

class DhikrPreset {
  final String id;
  final String title;
  final String arabic;
  final int target;

  const DhikrPreset({
    required this.id,
    required this.title,
    required this.arabic,
    required this.target,
  });
}

class VerseItem {
  final String ar;
  final String bn;

  const VerseItem({
    required this.ar,
    required this.bn,
  });
}

class SurahItem {
  final int number;
  final String arabic;
  final String banglaName;
  final String meaning;
  final int verses;
  final String revelation;
  final List<VerseItem> sampleVerses;

  const SurahItem({
    required this.number,
    required this.arabic,
    required this.banglaName,
    required this.meaning,
    required this.verses,
    required this.revelation,
    required this.sampleVerses,
  });
}

class DuaItem {
  final String id;
  final String category;
  final String title;
  final String arabic;
  final String banglaMeaning;
  final String reference;

  const DuaItem({
    required this.id,
    required this.category,
    required this.title,
    required this.arabic,
    required this.banglaMeaning,
    required this.reference,
  });
}

class CityPreset {
  final String name;
  final double lat;
  final double lng;

  const CityPreset(this.name, this.lat, this.lng);
}

class AmalItem {
  final String id;
  final String title;
  final int target;
  final IconData icon;

  const AmalItem(this.id, this.title, this.target, this.icon);
}

class AppStore extends ChangeNotifier {
  static const List<AmalItem> amalItems = [
    AmalItem('quran', 'কুরআন', 5, Icons.menu_book),
    AmalItem('hadith', 'হাদিস', 1, Icons.auto_stories),
    AmalItem('durood', 'দরুদ', 10, Icons.favorite_outline),
    AmalItem('istighfar', 'ইস্তিগফার', 100, Icons.eco_outlined),
    AmalItem('zikr', 'যিকির', 33, Icons.wb_sunny_outlined),
  ];

  final Map<String, int> amalCounts = {};
  final Map<String, int> history = {};
  String amalDate = dayKey(DateTime.now());
  int shareCount = 0;
  int hijriOffset = 0;

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int amalCount(AmalItem item) => amalCounts[item.id] ?? 0;

  bool amalDone(AmalItem item) => amalCount(item) >= item.target;

  int get completedAmalCount => amalItems.where(amalDone).length;

  /// ৫ ওয়াক্ত ও ৫ আমল মিলিয়ে আজকের অগ্রগতি (০ থেকে ১০০)।
  int get trackerPercent =>
      (completedWaqtCount + completedAmalCount) * 10;

  /// নতুন দিন শুরু হলে আগের দিনের ফল রেখে গণনা শূন্য করে।
  void ensureToday() {
    final today = dayKey(DateTime.now());
    if (amalDate == today) return;
    history[amalDate] = trackerPercent;
    while (history.length > 30) {
      final keys = history.keys.toList()..sort();
      history.remove(keys.first);
    }
    amalCounts.clear();
    for (final k in waqtDone.keys.toList()) {
      waqtDone[k] = false;
    }
    amalDate = today;
    notifyListeners();
    saveToDisk();
  }

  void addAmal(AmalItem item, [int step = 1]) {
    ensureToday();
    final next = amalCount(item) + step;
    amalCounts[item.id] = next > item.target ? item.target : next;
    notifyListeners();
    saveToDisk();
  }

  void resetAmal(AmalItem item) {
    ensureToday();
    amalCounts[item.id] = 0;
    notifyListeners();
    saveToDisk();
  }

  void addShare() {
    shareCount++;
    notifyListeners();
    saveToDisk();
  }

  void setHijriOffset(int value) {
    hijriOffset = value.clamp(-2, 2).toInt();
    notifyListeners();
    saveToDisk();
  }

  static const List<CityPreset> cities = [
    CityPreset('যশোর, বাংলাদেশ', 23.1634, 89.2182),
    CityPreset('ঢাকা, বাংলাদেশ', 23.8103, 90.4125),
    CityPreset('চট্টগ্রাম, বাংলাদেশ', 22.3569, 91.7832),
    CityPreset('খুলনা, বাংলাদেশ', 22.8456, 89.5403),
    CityPreset('রাজশাহী, বাংলাদেশ', 24.3745, 88.6042),
    CityPreset('সিলেট, বাংলাদেশ', 24.8949, 91.8687),
    CityPreset('রংপুর, বাংলাদেশ', 25.7439, 89.2752),
  ];

  static const List<DhikrPreset> dhikrPresets = [
    DhikrPreset(
      id: 'custom',
      title: 'সাধারণ',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      target: 33,
    ),
    DhikrPreset(
      id: 'subhan',
      title: 'সুবহানাল্লাহ',
      arabic: 'سُبْحَانَ اللَّهِ',
      target: 33,
    ),
    DhikrPreset(
      id: 'alhamdu',
      title: 'আলহামদুলিল্লাহ',
      arabic: 'الْحَمْدُ لِلَّهِ',
      target: 33,
    ),
    DhikrPreset(
      id: 'allahu',
      title: 'আল্লাহু আকবার',
      arabic: 'اللَّهُ أَكْبَرُ',
      target: 33,
    ),
    DhikrPreset(
      id: 'lailaha',
      title: 'লা ইলাহা ইল্লাল্লাহ',
      arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ',
      target: 100,
    ),
    DhikrPreset(
      id: 'astaghfir',
      title: 'আস্তাগফিরুল্লাহ',
      arabic: 'أَسْتَغْفِرُ اللَّهَ',
      target: 100,
    ),
    DhikrPreset(
      id: 'subhan_bihamdihi',
      title: 'সুবহানাল্লাহ ওয়া বিহামদিহি',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      target: 100,
    ),
    DhikrPreset(
      id: 'hawqala',
      title: 'লা হাওলা ওয়ালা কুওয়াতা',
      arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      target: 33,
    ),
    DhikrPreset(
      id: 'durood',
      title: 'দরুদ শরীফ',
      arabic: 'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ',
      target: 100,
    ),
  ];

  String cityName = 'যশোর, বাংলাদেশ';
  double latitude = 23.1634;
  double longitude = 89.2182;
  String madhhab = 'হানাফী';
  bool autoLocation = true;

  final Map<String, bool> waqtDone = {
    'ফজর': false,
    'যোহর': false,
    'আসর': false,
    'মাগরিব': false,
    'ইশা': false,
  };

  int get completedWaqtCount => waqtDone.values.where((v) => v).length;
  double get amalProgress => completedWaqtCount / 5.0;

  String selectedDhikrId = 'custom';
  int tasbihCount = 0;
  int tasbihTarget = 33;

  DhikrPreset get currentDhikr => dhikrPresets.firstWhere(
        (d) => d.id == selectedDhikrId,
        orElse: () => dhikrPresets.first,
      );

  String lastReadTitle = 'সূরা আল ফাতিহা • আয়াত ১';
  String lastReadSubtitle = 'শুরু করছি আল্লাহর নামে যিনি পরম করুণাময়, অতি দয়ালু।';
  final Set<int> bookmarkedSurahs = {1};
  final Set<String> bookmarkedDuas = {};

  bool dailyReminder = true;
  bool duroodReminder = true;
  bool istighfarReminder = false;

  File get _stateFile =>
      File('${Directory.systemTemp.path}/noor_daily_v2_state.json');

  Future<void> loadFromDisk() async {
    try {
      if (!await _stateFile.exists()) return;
      final data =
          jsonDecode(await _stateFile.readAsString()) as Map<String, dynamic>;
      if (data['cityName'] is String) cityName = data['cityName'] as String;
      if (data['latitude'] is num) {
        latitude = (data['latitude'] as num).toDouble();
      }
      if (data['longitude'] is num) {
        longitude = (data['longitude'] as num).toDouble();
      }
      if (data['madhhab'] is String) madhhab = data['madhhab'] as String;
      if (data['autoLocation'] is bool) {
        autoLocation = data['autoLocation'] as bool;
      }
      if (data['selectedDhikrId'] is String) {
        selectedDhikrId = data['selectedDhikrId'] as String;
      }
      if (data['tasbihCount'] is int) {
        tasbihCount = data['tasbihCount'] as int;
      }
      if (data['tasbihTarget'] is int) {
        tasbihTarget = data['tasbihTarget'] as int;
      }
      if (data['lastReadTitle'] is String) {
        lastReadTitle = data['lastReadTitle'] as String;
      }
      if (data['lastReadSubtitle'] is String) {
        lastReadSubtitle = data['lastReadSubtitle'] as String;
      }
      if (data['dailyReminder'] is bool) {
        dailyReminder = data['dailyReminder'] as bool;
      }
      if (data['duroodReminder'] is bool) {
        duroodReminder = data['duroodReminder'] as bool;
      }
      if (data['istighfarReminder'] is bool) {
        istighfarReminder = data['istighfarReminder'] as bool;
      }
      if (data['waqtDone'] is Map) {
        final m = Map<String, dynamic>.from(data['waqtDone'] as Map);
        for (final k in waqtDone.keys) {
          if (m[k] is bool) waqtDone[k] = m[k] as bool;
        }
      }
      if (data['bookmarkedSurahs'] is List) {
        bookmarkedSurahs
          ..clear()
          ..addAll((data['bookmarkedSurahs'] as List).whereType<int>());
      }
      if (data['bookmarkedDuas'] is List) {
        bookmarkedDuas
          ..clear()
          ..addAll((data['bookmarkedDuas'] as List).whereType<String>());
      }
      if (data['amalDate'] is String) amalDate = data['amalDate'] as String;
      if (data['amalCounts'] is Map) {
        (data['amalCounts'] as Map).forEach((k, v) {
          if (k is String && v is int) amalCounts[k] = v;
        });
      }
      if (data['history'] is Map) {
        (data['history'] as Map).forEach((k, v) {
          if (k is String && v is int) history[k] = v;
        });
      }
      if (data['shareCount'] is int) shareCount = data['shareCount'] as int;
      if (data['hijriOffset'] is int) {
        hijriOffset = data['hijriOffset'] as int;
      }
      notifyListeners();
      ensureToday();
    } catch (_) {}
  }

  Future<void> saveToDisk() async {
    try {
      await _stateFile.writeAsString(jsonEncode({
        'cityName': cityName,
        'latitude': latitude,
        'longitude': longitude,
        'madhhab': madhhab,
        'autoLocation': autoLocation,
        'selectedDhikrId': selectedDhikrId,
        'tasbihCount': tasbihCount,
        'tasbihTarget': tasbihTarget,
        'lastReadTitle': lastReadTitle,
        'lastReadSubtitle': lastReadSubtitle,
        'dailyReminder': dailyReminder,
        'duroodReminder': duroodReminder,
        'istighfarReminder': istighfarReminder,
        'waqtDone': waqtDone,
        'amalDate': amalDate,
        'amalCounts': amalCounts,
        'history': history,
        'shareCount': shareCount,
        'hijriOffset': hijriOffset,
        'bookmarkedSurahs': bookmarkedSurahs.toList(),
        'bookmarkedDuas': bookmarkedDuas.toList(),
      }));
    } catch (_) {}
  }

  void setLocation({
    required String name,
    required double lat,
    required double lng,
    required String school,
  }) {
    cityName = name;
    latitude = lat;
    longitude = lng;
    madhhab = school;
    autoLocation = false;
    notifyListeners();
    saveToDisk();
  }

  void setMadhhab(String school) {
    madhhab = school;
    notifyListeners();
    saveToDisk();
  }

  /// ফোনের GPS থেকে অবস্থান নেয়। সফল হলে null, না হলে সমস্যার বার্তা ফেরত দেয়।
  Future<String?> detectLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return 'ফোনের লোকেশন (GPS) চালু করুন';
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return 'লোকেশন অনুমতি দেওয়া হয়নি';
      }
      if (permission == LocationPermission.deniedForever) {
        return 'ফোনের Settings থেকে অ্যাপটিকে লোকেশন অনুমতি দিন';
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      latitude = position.latitude;
      longitude = position.longitude;
      cityName = 'আমার বর্তমান অবস্থান';
      autoLocation = true;
      notifyListeners();
      await saveToDisk();
      return null;
    } catch (_) {
      return 'অবস্থান পাওয়া যায়নি, খোলা জায়গায় আবার চেষ্টা করুন';
    }
  }

  void toggleWaqt(String name) {
    ensureToday();
    if (!waqtDone.containsKey(name)) return;
    waqtDone[name] = !(waqtDone[name] ?? false);
    notifyListeners();
    saveToDisk();
  }

  void selectDhikr(DhikrPreset preset) {
    selectedDhikrId = preset.id;
    tasbihTarget = preset.target;
    notifyListeners();
    saveToDisk();
  }

  void incrementTasbih() {
    tasbihCount++;
    notifyListeners();
    saveToDisk();
  }

  void resetTasbih() {
    tasbihCount = 0;
    notifyListeners();
    saveToDisk();
  }

  void setTasbihTarget(int target) {
    tasbihTarget = target;
    notifyListeners();
    saveToDisk();
  }

  void setLastRead(String title, String subtitle) {
    lastReadTitle = title;
    lastReadSubtitle = subtitle;
    notifyListeners();
    saveToDisk();
  }

  void toggleSurahBookmark(int number) {
    if (bookmarkedSurahs.contains(number)) {
      bookmarkedSurahs.remove(number);
    } else {
      bookmarkedSurahs.add(number);
    }
    notifyListeners();
    saveToDisk();
  }

  void toggleDuaBookmark(String id) {
    if (bookmarkedDuas.contains(id)) {
      bookmarkedDuas.remove(id);
    } else {
      bookmarkedDuas.add(id);
    }
    notifyListeners();
    saveToDisk();
  }

  void toggleSetting(String key) {
    if (key == 'daily') dailyReminder = !dailyReminder;
    if (key == 'durood') duroodReminder = !duroodReminder;
    if (key == 'istighfar') istighfarReminder = !istighfarReminder;
    notifyListeners();
    saveToDisk();
  }

  ({
    DateTime sunrise,
    DateTime sunset,
    List<PrayerSlot> prayers,
    PrayerSlot currentPrayer,
    PrayerSlot nextPrayer,
    Duration remainingInCurrent,
  }) computePrayers(DateTime now) {
    // সূর্যের অবস্থান থেকে হিসাব (করাচি পদ্ধতি: ফজর ১৮°, ইশা ১৮°)
    const rad = math.pi / 180.0;
    final d = DateTime.utc(now.year, now.month, now.day, 12)
                .difference(DateTime.utc(2000, 1, 1, 12))
                .inDays -
            longitude / 360.0;
    final g = (357.529 + 0.98560028 * d) * rad;
    final q = (280.459 + 0.98564736 * d) % 360.0;
    final l = (q + 1.915 * math.sin(g) + 0.020 * math.sin(2 * g)) * rad;
    final e = (23.439 - 0.00000036 * d) * rad;
    final ra =
        math.atan2(math.cos(e) * math.sin(l), math.cos(l)) / rad / 15.0;
    final eqTime = ((q / 15.0 - ra + 12.0) % 24.0) - 12.0;
    final decl = math.asin(math.sin(e) * math.sin(l));
    final lat = latitude * rad;
    final zone = now.timeZoneOffset.inMinutes / 60.0;
    final noon = 12.0 + zone - longitude / 15.0 - eqTime;

    double hourAngle(double altitude) {
      final x = (math.sin(altitude) - math.sin(lat) * math.sin(decl)) /
          (math.cos(lat) * math.cos(decl));
      return math.acos(x.clamp(-1.0, 1.0)) / rad / 15.0;
    }

    DateTime atHour(double hour) => DateTime(now.year, now.month, now.day)
        .add(Duration(minutes: (hour * 60).round()));

    final asrFactor = madhhab == 'হানাফী' ? 2.0 : 1.0;
    final asrAltitude =
        math.atan(1.0 / (asrFactor + math.tan((lat - decl).abs())));

    final fajrStart = atHour(noon - hourAngle(-18 * rad));
    final sunrise = atHour(noon - hourAngle(-0.833 * rad));
    // মধ্যাহ্নের নিষিদ্ধ সময় শেষে যোহর শুরু
    final dhuhrStart = atHour(noon).add(const Duration(minutes: 4));
    final asrStart = atHour(noon + hourAngle(asrAltitude));
    final maghribStart = atHour(noon + hourAngle(-0.833 * rad));
    final ishaStart = atHour(noon + hourAngle(-18 * rad));

    final prayers = [
      PrayerSlot(
        name: 'ফজর',
        start: fajrStart,
        end: sunrise,
        icon: Icons.wb_twilight,
      ),
      PrayerSlot(
        name: 'যোহর',
        start: dhuhrStart,
        end: asrStart,
        icon: Icons.wb_sunny,
      ),
      PrayerSlot(
        name: 'আসর',
        start: asrStart,
        end: maghribStart,
        icon: Icons.light_mode,
      ),
      PrayerSlot(
        name: 'মাগরিব',
        start: maghribStart,
        end: ishaStart,
        icon: Icons.nights_stay,
      ),
      PrayerSlot(
        name: 'ইশা',
        start: ishaStart,
        end: fajrStart.add(const Duration(days: 1)),
        icon: Icons.bedtime,
      ),
    ];

    PrayerSlot current = prayers.last;
    PrayerSlot next = prayers.first;
    Duration remaining = Duration.zero;

    if (now.isBefore(fajrStart)) {
      current = prayers.last;
      next = prayers.first;
      remaining = fajrStart.difference(now);
    } else if (now.isBefore(sunrise)) {
      current = prayers[0];
      next = prayers[1];
      remaining = sunrise.difference(now);
    } else if (now.isBefore(dhuhrStart)) {
      current = prayers[0];
      next = prayers[1];
      remaining = dhuhrStart.difference(now);
    } else if (now.isBefore(asrStart)) {
      current = prayers[1];
      next = prayers[2];
      remaining = asrStart.difference(now);
    } else if (now.isBefore(maghribStart)) {
      current = prayers[2];
      next = prayers[3];
      remaining = maghribStart.difference(now);
    } else if (now.isBefore(ishaStart)) {
      current = prayers[3];
      next = prayers[4];
      remaining = ishaStart.difference(now);
    } else {
      current = prayers[4];
      next = prayers[0];
      remaining = fajrStart.add(const Duration(days: 1)).difference(now);
    }

    return (
      sunrise: sunrise,
      sunset: maghribStart,
      prayers: prayers,
      currentPrayer: current,
      nextPrayer: next,
      remainingInCurrent: remaining.isNegative ? Duration.zero : remaining,
    );
  }

  static const List<List<dynamic>> _rawSurahs = [
    [1, 'الفاتحة', 'সূরা আল ফাতিহা', 'সূচনা', 7, 'মাক্কী'],
    [2, 'البقرة', 'সূরা আল-বাকারা', 'গাভী', 286, 'মাদানী'],
    [3, 'آل عمران', 'সূরা আলে ইমরান', 'ইমরানের পরিবার', 200, 'মাদানী'],
    [4, 'النساء', 'সূরা আন-নিসা', 'নারী', 176, 'মাদানী'],
    [5, 'المائدة', 'সূরা আল-মায়িদাহ', 'খাদ্য পরিবেশিত টেবিল', 120, 'মাদানী'],
    [6, 'الأنعام', 'সূরা আল-আনআম', 'গবাদি পশু', 165, 'মাক্কী'],
    [7, 'الأعراف', 'সূরা আল-আরাফ', 'উঁচু স্থান', 206, 'মাক্কী'],
    [8, 'الأنفال', 'সূরা আল-আনফাল', 'যুদ্ধলব্ধ সম্পদ', 75, 'মাদানী'],
    [9, 'التوبة', 'সূরা আত-তাওবাহ', 'অনুশোচনা', 129, 'মাদানী'],
    [10, 'يونس', 'সূরা ইউনুস', 'নবী ইউনুস', 109, 'মাক্কী'],
    [11, 'هود', 'সূরা হুদ', 'নবী হুদ', 123, 'মাক্কী'],
    [12, 'يوسف', 'সূরা ইউসুফ', 'নবী ইউসুফ', 111, 'মাক্কী'],
    [13, 'الرعد', 'সূরা আর-রাদ', 'বজ্রধ্বনি', 43, 'মাদানী'],
    [14, 'إبراهيم', 'সূরা ইবরাহীম', 'নবী ইবরাহীম', 52, 'মাক্কী'],
    [15, 'الحجر', 'সূরা আল-হিজর', 'পাথুরে ভূমি', 99, 'মাক্কী'],
    [16, 'النحل', 'সূরা আন-নাহল', 'মৌমাছি', 128, 'মাক্কী'],
    [17, 'الإسراء', 'সূরা আল-ইসরা', 'রাত্রি ভ্রমণ', 111, 'মাক্কী'],
    [18, 'الكهف', 'সূরা আল-কাহফ', 'গুহা', 110, 'মাক্কী'],
    [19, 'مريم', 'সূরা মারইয়াম', 'মারইয়াম', 98, 'মাক্কী'],
    [20, 'طه', 'সূরা ত্ব-হা', 'ত্ব-হা', 135, 'মাক্কী'],
    [21, 'الأنبياء', 'সূরা আল-আম্বিয়া', 'নবীগণ', 112, 'মাক্কী'],
    [22, 'الحج', 'সূরা আল-হজ্জ', 'হজ্জ', 78, 'মাদানী'],
    [23, 'المؤمنون', 'সূরা আল-মু’মিনূন', 'বিশ্বাসীগণ', 118, 'মাক্কী'],
    [24, 'النور', 'সূরা আন-নূর', 'আলো', 64, 'মাদানী'],
    [25, 'الفرقان', 'সূরা আল-ফুরকান', 'সত্য-মিথ্যার পার্থক্যকারী', 77, 'মাক্কী'],
    [26, 'الشعراء', 'সূরা আশ-শুআরা', 'কবিগণ', 227, 'মাক্কী'],
    [27, 'النمل', 'সূরা আন-নামল', 'পিপীলিকা', 93, 'মাক্কী'],
    [28, 'القصص', 'সূরা আল-কাসাস', 'ঘটনা', 88, 'মাক্কী'],
    [29, 'العنكبوت', 'সূরা আল-আনকাবূত', 'মাকড়সা', 69, 'মাক্কী'],
    [30, 'الروم', 'সূরা আর-রূম', 'রোমান জাতি', 60, 'মাক্কী'],
    [31, 'لقمان', 'সূরা লুকমান', 'হাকীম লুকমান', 34, 'মাক্কী'],
    [32, 'السجدة', 'সূরা আস-সাজদাহ', 'সিজদাহ', 30, 'মাক্কী'],
    [33, 'الأحزاب', 'সূরা আল-আহযাব', 'জোটসমূহ', 73, 'মাদানী'],
    [34, 'سبأ', 'সূরা সাবা', 'সাবা গোত্র', 54, 'মাক্কী'],
    [35, 'فاطر', 'সূরা ফাতির', 'স্রষ্টা', 45, 'মাক্কী'],
    [36, 'يس', 'সূরা ইয়াসীন', 'ইয়াসীন', 83, 'মাক্কী'],
    [37, 'الصافات', 'সূরা আস-সাফফাত', 'সারিবদ্ধভাবে দাঁড়ানো', 182, 'মাক্কী'],
    [38, 'ص', 'সূরা সোয়াদ', 'সোয়াদ', 88, 'মাক্কী'],
    [39, 'الزمر', 'সূরা আয-যুমার', 'দলবদ্ধ জনতা', 75, 'মাক্কী'],
    [40, 'غافر', 'সূরা গাফির', 'ক্ষমাশীল', 85, 'মাক্কী'],
    [41, 'فصلت', 'সূরা ফুসসিলাত', 'স্পষ্ট বিবৃত', 54, 'মাক্কী'],
    [42, 'الشورى', 'সূরা আশ-শূরা', 'পরামর্শ', 53, 'মাক্কী'],
    [43, 'الزخرف', 'সূরা আয-যুখরুফ', 'সোনালী অলংকার', 89, 'মাক্কী'],
    [44, 'الدخان', 'সূরা আদ-দুখান', 'ধোঁয়া', 59, 'মাক্কী'],
    [45, 'الجاثية', 'সূরা আল-জাসিয়াহ', 'নতজানু', 37, 'মাক্কী'],
    [46, 'الأحقاف', 'সূরা আল-আহকাফ', 'বালুকাময় পাহাড়', 35, 'মাক্কী'],
    [47, 'محمد', 'সূরা মুহাম্মাদ', 'মুহাম্মাদ ﷺ', 38, 'মাদানী'],
    [48, 'الفتح', 'সূরা আল-ফাতহ', 'বিজয়', 29, 'মাদানী'],
    [49, 'الحجرات', 'সূরা আল-হুজুরাত', 'বাসকক্ষসমূহ', 18, 'মাদানী'],
    [50, 'ق', 'সূরা ক্বাফ', 'ক্বাফ', 45, 'মাক্কী'],
    [51, 'الذاريات', 'সূরা আয-যারিয়াত', 'বিক্ষেপণকারী বাতাস', 60, 'মাক্কী'],
    [52, 'الطور', 'সূরা আত-তূর', 'তূর পর্বত', 49, 'মাক্কী'],
    [53, 'النجم', 'সূরা আন-নাজম', 'তারকা', 62, 'মাক্কী'],
    [54, 'القمر', 'সূরা আল-ক্বামার', 'চন্দ্র', 55, 'মাক্কী'],
    [55, 'الرحمن', 'সূরা আর-রাহমান', 'পরম করুণাময়', 78, 'মাদানী'],
    [56, 'الواقعة', 'সূরা আল-ওয়াকিয়াহ', 'নিশ্চিত ঘটনা', 96, 'মাক্কী'],
    [57, 'الحديد', 'সূরা আল-হাদীদ', 'লোহা', 29, 'মাদানী'],
    [58, 'المجادلة', 'সূরা আল-মুজাদালাহ', 'তর্ক-বিতর্ক', 22, 'মাদানী'],
    [59, 'الحشر', 'সূরা আল-হাশর', 'সমাবেশ', 24, 'মাদানী'],
    [60, 'الممتحنة', 'সূরা আল-মুমতাহিনাহ', 'পরীক্ষিত নারী', 13, 'মাদানী'],
    [61, 'الصف', 'সূরা আস-সফ', 'সারিবদ্ধ বাহিনী', 14, 'মাদানী'],
    [62, 'الجمعة', 'সূরা আল-জুমুআহ', 'শুক্রবার', 11, 'মাদানী'],
    [63, 'المنافقون', 'সূরা আল-মুনাফিকূন', 'কপট বিশ্বাসীগণ', 11, 'মাদানী'],
    [64, 'التغابن', 'সূরা আত-তাগাবুন', 'প্রতারণা উন্মোচন', 18, 'মাদানী'],
    [65, 'الطلاق', 'সূরা আত-তালাক', 'তালাক', 12, 'মাদানী'],
    [66, 'التحريم', 'সূরা আত-তাহরীম', 'নিষিদ্ধকরণ', 12, 'মাদানী'],
    [67, 'الملك', 'সূরা আল-মুলক', 'সার্বভৌমত্ব', 30, 'মাক্কী'],
    [68, 'القلم', 'সূরা আল-কালাম', 'কলম', 52, 'মাক্কী'],
    [69, 'الحاقة', 'সূরা আল-হাক্কাহ', 'নিশ্চিত সত্য', 52, 'মাক্কী'],
    [70, 'المعارج', 'সূরা আল-মাআরিজ', 'উন্নয়নের সোপান', 44, 'মাক্কী'],
    [71, 'نوح', 'সূরা নূহ', 'নবী নূহ', 28, 'মাক্কী'],
    [72, 'الجن', 'সূরা আল-জিন', 'জিন জাতি', 28, 'মাক্কী'],
    [73, 'المزمل', 'সূরা আল-মুযযাম্মিল', 'বস্ত্রাবৃত', 20, 'মাক্কী'],
    [74, 'المدثر', 'সূরা আল-মুদ্দাসসির', 'চাদরাবৃত', 56, 'মাক্কী'],
    [75, 'القيامة', 'সূরা আল-ক্বিয়ামাহ', 'পুনরুত্থান', 40, 'মাক্কী'],
    [76, 'الإنسان', 'সূরা আল-ইনসান', 'মানুষ', 31, 'মাদানী'],
    [77, 'المرسلات', 'সূরা আল-মুরসালাত', 'প্রেরিত ফেরেশতাগণ', 50, 'মাক্কী'],
    [78, 'النبأ', 'সূরা আন-নাবা', 'মহাসংবাদ', 40, 'মাক্কী'],
    [79, 'النازعات', 'সূরা আন-নাযিআত', 'প্রবলভাবে আকর্ষণকারী', 46, 'মাক্কী'],
    [80, 'عبس', 'সূরা আবাসা', 'ভ্রু কুঞ্চিত করলেন', 42, 'মাক্কী'],
    [81, 'التكوير', 'সূরা আত-তাকভীর', 'অন্ধকারাচ্ছন্ন হওয়া', 29, 'মাক্কী'],
    [82, 'الإنفطار', 'সূরা আল-ইনফিতার', 'বিদীর্ণ হওয়া', 19, 'মাক্কী'],
    [83, 'المطففين', 'সূরা আল-মুতাফফিফীন', 'মাপে কম দেওয়া', 36, 'মাক্কী'],
    [84, 'الإنشقاق', 'সূরা আল-ইনশিকাক', 'বিদীর্ণ হওয়া', 25, 'মাক্কী'],
    [85, 'البروج', 'সূরা আল-বুরূজ', 'নক্ষত্রপুঞ্জ', 22, 'মাক্কী'],
    [86, 'الطارق', 'সূরা আত-তারিক্ব', 'রাতের আগন্তুক', 17, 'মাক্কী'],
    [87, 'الأعلى', 'সূরা আল-আ’লা', 'সর্বোচ্চ', 19, 'মাক্কী'],
    [88, 'الغاشية', 'সূরা আল-গাশিয়াহ', 'আচ্ছন্নকারী ঘটনা', 26, 'মাক্কী'],
    [89, 'الفجر', 'সূরা আল-ফাজর', 'প্রভাত', 30, 'মাক্কী'],
    [90, 'البلد', 'সূরা আল-বালাদ', 'নগরী', 20, 'মাক্কী'],
    [91, 'الشمس', 'সূরা আশ-শামস', 'সূর্য', 15, 'মাক্কী'],
    [92, 'الليل', 'সূরা আল-লাইল', 'রাত্রি', 21, 'মাক্কী'],
    [93, 'الضحى', 'সূরা আদ-দুহা', 'পূর্বাহ্নের আলো', 11, 'মাক্কী'],
    [94, 'الشرح', 'সূরা আশ-শারহ', 'বক্ষ প্রশস্তকরণ', 8, 'মাক্কী'],
    [95, 'التين', 'সূরা আত-তীন', 'ডুমুর বা আঞ্জীর', 8, 'মাক্কী'],
    [96, 'العلق', 'সূরা আল-আলাক', 'জমাট রক্তপিণ্ড', 19, 'মাক্কী'],
    [97, 'القدر', 'সূরা আল-ক্বদর', 'মহিমান্বিত রজনী', 5, 'মাক্কী'],
    [98, 'البينة', 'সূরা আল-বাইয়িনাহ', 'স্পষ্ট প্রমাণ', 8, 'মাদানী'],
    [99, 'الزلزلة', 'সূরা আয-যিলযালাহ', 'প্রবল কম্পন', 8, 'মাদানী'],
    [100, 'العاديات', 'সূরা আল-আদিয়াত', 'দ্রুতগামী অশ্বরাজি', 11, 'মাক্কী'],
    [101, 'القارعة', 'সূরা আল-ক্বারিআহ', 'মহাসংকট', 11, 'মাক্কী'],
    [102, 'التكاثر', 'সূরা আত-তাকাসুর', 'প্রাচুর্যের প্রতিযোগিতা', 8, 'মাক্কী'],
    [103, 'العصر', 'সূরা আল-আসর', 'সময়', 3, 'মাক্কী'],
    [104, 'الهمزة', 'সূরা আল-হুমাযাহ', 'পরনিন্দাকারী', 9, 'মাক্কী'],
    [105, 'الفيل', 'সূরা আল-ফীল', 'হস্তী', 5, 'মাক্কী'],
    [106, 'قريش', 'সূরা কুরাইশ', 'কুরাইশ গোত্র', 4, 'মাক্কী'],
    [107, 'الماعون', 'সূরা আল-মাঊন', 'নিত্যপ্রয়োজনীয় সামগ্রী', 7, 'মাক্কী'],
    [108, 'الكوثر', 'সূরা আল-কাওসার', 'প্রচুর কল্যাণ', 3, 'মাক্কী'],
    [109, 'الكافرون', 'সূরা আল-কাফিরূন', 'অবিশ্বাসীগণ', 6, 'মাক্কী'],
    [110, 'النصر', 'সূরা আন-নাসর', 'সাহায্য', 3, 'মাদানী'],
    [111, 'المسد', 'সূরা আল-মাসাদ', 'খেজুরের আঁশ', 5, 'মাক্কী'],
    [112, 'الإخلاص', 'সূরা আল-ইখলাস', 'একত্ববাদ', 4, 'মাক্কী'],
    [113, 'الفلق', 'সূরা আল-ফালাক', 'ঊষাকাল', 5, 'মাক্কী'],
    [114, 'الناس', 'সূরা আন-নাস', 'মানবজাতি', 6, 'মাক্কী'],
  ];

  static final List<SurahItem> surahs = _rawSurahs.map((r) {
    final no = r[0] as int;
    final ar = r[1] as String;
    final bnName = r[2] as String;
    final meaning = r[3] as String;
    final verses = r[4] as int;
    final rev = r[5] as String;

    final verseList = no == 1
        ? const [
            VerseItem(
              ar: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
              bn: 'শুরু করছি আল্লাহর নামে যিনি পরম করুণাময়, অতি দয়ালু।',
            ),
            VerseItem(
              ar: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
              bn: 'সকল প্রশংসা জগতসমূহের প্রতিপালক আল্লাহরই,',
            ),
            VerseItem(
              ar: 'الرَّحْمَٰنِ الرَّحِيمِ',
              bn: 'যিনি দয়াময়, পরম দয়ালু,',
            ),
            VerseItem(
              ar: 'مَالِكِ يَوْمِ الدِّينِ',
              bn: 'কর্মফল দিবসের মালিক।',
            ),
            VerseItem(
              ar: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
              bn: 'আমরা শুধু তোমারই ইবাদত করি, শুধু তোমারই সাহায্য প্রার্থনা করি,',
            ),
            VerseItem(
              ar: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
              bn: 'আমাদেরকে সরল সঠিক পথ প্রদর্শন কর,',
            ),
            VerseItem(
              ar: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
              bn: 'তাদের পথ, যাদেরকে তুমি অনুগ্রহ দান করেছ, তাদের পথ নয় যারা ক্রোধ-নিপতিত ও পথভ্রষ্ট।',
            ),
          ]
        : [
            VerseItem(
              ar: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ • سُورَةُ $ar',
              bn: 'আয়াত ১ ($bnName — $meaning): পরম করুণাময় আল্লাহর নামে শুরু করছি।',
            ),
            VerseItem(
              ar: 'إِنَّ هَٰذَا الْقُرْآنَ يَهْدِي لِلَّتِي هِيَ أَقْوَمُ',
              bn: 'পরিচিতি ($bnName): মোট আয়াত $versesটি, অবতীর্ণ হয়েছে ($rev)।',
            ),
          ];

    return SurahItem(
      number: no,
      arabic: ar,
      banglaName: bnName,
      meaning: meaning,
      verses: verses,
      revelation: rev,
      sampleVerses: verseList,
    );
  }).toList();

  static const List<DuaItem> duas = [
    DuaItem(
      id: 'd1',
      category: 'সকাল-সন্ধ্যার যিকর',
      title: 'সকাল-সন্ধ্যার দোয়া',
      arabic: 'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ',
      banglaMeaning:
          'হে আল্লাহ! আপনারই সাহায্যে আমরা সকালে উপনীত হয়েছি, আপনারই সাহায্যে সন্ধ্যায় উপনীত হয়েছি, আপনারই সাহায্যে আমরা জীবিত থাকি এবং আপনারই সাহায্যে মৃত্যুবরণ করি।',
      reference: 'তিরমিযী: ৩৩৯১',
    ),
    DuaItem(
      id: 'd2',
      category: 'দৈনন্দিন জীবন',
      title: 'ঘর থেকে বের হওয়ার দোয়া',
      arabic:
          'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      banglaMeaning:
          'আল্লাহর নামে বের হচ্ছি, আল্লাহর ওপর ভরসা করছি; আল্লাহ ছাড়া কোনো ক্ষমতা ও শক্তি নেই।',
      reference: 'আবু দাউদ: ৫০৯৫',
    ),
    DuaItem(
      id: 'd3',
      category: 'সালাত-নামাজ',
      title: 'নামাজ শেষে ইস্তিগফার',
      arabic:
          'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّمُ وَأَتُوبُ إِلَيْهِ',
      banglaMeaning:
          'আমি মহান আল্লাহর কাছে ক্ষমা প্রার্থনা করছি, যিনি ছাড়া কোনো সত্য ইলাহ নেই, যিনি চিরঞ্জীব ও সবকিছুর ধারক, এবং তাঁরই দিকে ফিরে যাচ্ছি।',
      reference: 'আবু দাউদ: ১৫১৭',
    ),
    DuaItem(
      id: 'd4',
      category: 'সাওম',
      title: 'ইফতারের দোয়া',
      arabic: 'اللَّهُمَّ إِنِّي لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ',
      banglaMeaning:
          'হে আল্লাহ! আমি আপনারই সন্তুষ্টির জন্য রোজা রেখেছি এবং আপনারই দেওয়া রিযিক দিয়ে ইফতার করছি।',
      reference: 'আবু দাউদ: ২৩৫৮',
    ),
    DuaItem(
      id: 'd5',
      category: 'কুরআন থেকে',
      title: 'উত্তম জীবন ও ক্ষমার দোয়া',
      arabic:
          'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      banglaMeaning:
          'হে আমাদের রব! আমাদের দুনিয়াতে কল্যাণ দিন এবং আখিরাতেও কল্যাণ দিন, আর আমাদের জাহান্নামের আগুন থেকে রক্ষা করুন।',
      reference: 'সূরা আল-বাকারা: ২০১',
    ),
  ];
}

class AppStoreProvider extends InheritedNotifier<AppStore> {
  const AppStoreProvider({
    super.key,
    required AppStore store,
    required super.child,
  }) : super(notifier: store);

  static AppStore of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<AppStoreProvider>();
    assert(provider != null, 'AppStoreProvider not found in context');
    return provider!.notifier!;
  }
}
