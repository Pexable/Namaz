import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';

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

class SurahItem {
  final int number;
  final String arabic;
  final String banglaName;
  final String meaning;
  final int verses;
  final String revelation;
  final List> sampleVerses;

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

class AppStore extends ChangeNotifier {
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
    DhikrPreset(id: 'custom', title: 'সাধারণ', arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', target: 33),
    DhikrPreset(id: 'subhan', title: 'সুবহানাল্লাহ', arabic: 'سُبْحَانَ اللَّهِ', target: 33),
    DhikrPreset(id: 'alhamdu', title: 'আলহামদুলিল্লাহ', arabic: 'الْحَمْدُ لِلَّهِ', target: 33),
    DhikrPreset(id: 'allahu', title: 'আল্লাহু আকবার', arabic: 'اللَّهُ أَكْبَرُ', target: 33),
    DhikrPreset(id: 'lailaha', title: 'লা ইলাহা ইল্লাল্লাহ', arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ', target: 100),
    DhikrPreset(id: 'astaghfir', title: 'আস্তাগফিরুল্লাহ', arabic: 'أَسْتَغْفِرُ اللَّهَ', target: 100),
    DhikrPreset(id: 'subhan_bihamdihi', title: 'সুবহানাল্লাহ ওয়া বিহামদিহি', arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', target: 100),
    DhikrPreset(id: 'hawqala', title: 'লা হাওলা ওয়ালা কুওয়াতা', arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ', target: 33),
    DhikrPreset(id: 'durood', title: 'দরুদ শরীফ', arabic: 'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ', target: 100),
  ];

  // অবস্থান ও মাজহাব
  String cityName = 'যশোর, বাংলাদেশ';
  double latitude = 23.1634;
  double longitude = 89.2182;
  String madhhab = 'হানাফী';

  // আমল ট্র্যাকার
  final Map<String, bool> waqtDone = {
    'ফজর': false,
    'যোহর': false,
    'আসর': false,
    'মাগরিব': false,
    'ইশা': false,
  };

  int get completedWaqtCount => waqtDone.values.where((v) => v).length;
  double get amalProgress => completedWaqtCount / 5.0;

  // তাসবিহ স্টেট
  String selectedDhikrId = 'custom';
  int tasbihCount = 0;
  int tasbihTarget = 33;

  DhikrPreset get currentDhikr => dhikrPresets.firstWhere(
        (d) => d.id == selectedDhikrId,
        orElse: () => dhikrPresets.first,
      );

  // কুরআন ও দোয়া বুকমার্ক / লাস্ট রিড
  String lastReadTitle = 'সূরা আল-ফাতিহা • আয়াত ১';
  String lastReadSubtitle = 'শুরু করছি আল্লাহর নামে যিনি পরম করুণাময়, অতি দয়ালু।';
  final Set<int> bookmarkedSurahs = {1};
  final Set<String> bookmarkedDuas = {};

  // রিমাইন্ডার
  bool dailyReminder = true;
  bool duroodReminder = true;
  bool istighfarReminder = false;

  File get _stateFile => File('${Directory.systemTemp.path}/noor_daily_v2_state.json');

  Future<void> loadFromDisk() async {
    try {
      if (!await _stateFile.exists()) return;
      final data = jsonDecode(await _stateFile.readAsString()) as Map<String, dynamic>;
      if (data['cityName'] is String) cityName = data['cityName'] as String;
      if (data['latitude'] is num) latitude = (data['latitude'] as num).toDouble();
      if (data['longitude'] is num) longitude = (data['longitude'] as num).toDouble();
      if (data['madhhab'] is String) madhhab = data['madhhab'] as String;
      if (data['selectedDhikrId'] is String) selectedDhikrId = data['selectedDhikrId'] as String;
      if (data['tasbihCount'] is int) tasbihCount = data['tasbihCount'] as int;
      if (data['tasbihTarget'] is int) tasbihTarget = data['tasbihTarget'] as int;
      if (data['lastReadTitle'] is String) lastReadTitle = data['lastReadTitle'] as String;
      if (data['lastReadSubtitle'] is String) lastReadSubtitle = data['lastReadSubtitle'] as String;
      if (data['dailyReminder'] is bool) dailyReminder = data['dailyReminder'] as bool;
      if (data['duroodReminder'] is bool) duroodReminder = data['duroodReminder'] as bool;
      if (data['istighfarReminder'] is bool) istighfarReminder = data['istighfarReminder'] as bool;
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
      notifyListeners();
    } catch (_) {}
  }

  Future<void> saveToDisk() async {
    try {
      await _stateFile.writeAsString(jsonEncode({
        'cityName': cityName,
        'latitude': latitude,
        'longitude': longitude,
        'madhhab': madhhab,
        'selectedDhikrId': selectedDhikrId,
        'tasbihCount': tasbihCount,
        'tasbihTarget': tasbihTarget,
        'lastReadTitle': lastReadTitle,
        'lastReadSubtitle': lastReadSubtitle,
        'dailyReminder': dailyReminder,
        'duroodReminder': duroodReminder,
        'istighfarReminder': istighfarReminder,
        'waqtDone': waqtDone,
        'bookmarkedSurahs': bookmarkedSurahs.toList(),
        'bookmarkedDuas': bookmarkedDuas.toList(),
      }));
    } catch (_) {}
  }

  void setLocation({required String name, required double lat, required double lng, required String school}) {
    cityName = name;
    latitude = lat;
    longitude = lng;
    madhhab = school;
    notifyListeners();
    saveToDisk();
  }

  void toggleWaqt(String name) {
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

  // সৌর অবস্থান (Solar calculation) ভিত্তিক ওয়াক্ত ও সূর্যোদয়/সূর্যাস্ত হিসাব
  ({
    DateTime sunrise,
    DateTime sunset,
    List<PrayerSlot> prayers,
    PrayerSlot currentPrayer,
    PrayerSlot nextPrayer,
    Duration remainingInCurrent,
  }) computePrayers(DateTime now) {
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
    // বাংলাদেশ UTC+6 ধরে দ্রাঘিমাংশ সামঞ্জস্য (90°E রেফারেন্স)
    final lonOffsetMinutes = (90.0 - longitude) * 4.0;
    final seasonalShiftMinutes = 12.0 * math.sin(2 * math.pi * (dayOfYear - 80) / 365.0);
    final dayLengthFactor = math.cos(latitude * math.pi / 180.0);

    DateTime atMinutes(double totalMinutesFromMidnight) {
      final adjusted = totalMinutesFromMidnight + lonOffsetMinutes;
      final h = (adjusted ~/ 60).clamp(0, 23);
      final m = (adjusted.round() % 60).abs().clamp(0, 59);
      return DateTime(now.year, now.month, now.day, h, m);
    }

    final fajrStart = atMinutes(5 * 60 + 5 + seasonalShiftMinutes * 0.6);
    final sunrise = atMinutes(6 * 60 + 25 + seasonalShiftMinutes * 0.7);
    final dhuhrStart = atMinutes(11 * 60 + 55 + seasonalShiftMinutes * 0.4);
    final asrMultiplier = madhhab == 'হানাফী' ? 1.0 : 0.78;
    final asrStart = atMinutes(15 * 60 + 40 * asrMultiplier + seasonalShiftMinutes * 0.5 * dayLengthFactor);
    final maghribStart = atMinutes(17 * 60 + 16 + seasonalShiftMinutes * 0.7);
    final ishaStart = atMinutes(18 * 60 + 36 + seasonalShiftMinutes * 0.6);

    final prayers = [
      PrayerSlot(name: 'ফজর', start: fajrStart, end: sunrise, icon: Icons.wb_twilight),
      PrayerSlot(name: 'যুহর', start: dhuhrStart, end: asrStart, icon: Icons.wb_sunny),
      PrayerSlot(name: 'আসর', start: asrStart, end: maghribStart, icon: Icons.light_mode),
      PrayerSlot(name: 'মাগরিব', start: maghribStart, end: ishaStart, icon: Icons.nights_stay),
      PrayerSlot(name: 'ইশা', start: ishaStart, end: fajrStart.add(const Duration(days: 1)), icon: Icons.bedtime),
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
      // সূর্যোদয়ের পর থেকে যুহরের আগে পর্যন্ত পরবর্তী ওয়াক্ত যুহর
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

  static final List<SurahItem> surahs = [
    SurahItem(
      number: 1,
      arabic: 'الفاتحة',
      banglaName: 'সূরা আল ফাতিহা',
      meaning: 'সূচনা',
      verses: 7,
      revelation: 'মাক্কী',
      sampleVerses: [
        {'ar': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', 'bn': 'শুরু করছি আল্লাহর নামে যিনি পরম করুণাময়, অতি দয়ালু।'},
        {'ar': 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', 'bn': 'সকল প্রশংসা জগতসমূহের প্রতিপালক আল্লাহরই,'},
        {'ar': 'الرَّحْمَٰنِ الرَّحِيمِ', 'bn': 'যিনি দয়াময়, পরম দয়ালু,'},
        {'ar': 'مَالِكِ يَوْمِ الدِّينِ', 'bn': 'কর্মফল দিবসের মালিক।'},
        {'ar': 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ', 'bn': 'আমরা শুধু তোমারই ইবাদত করি, শুধু তোমারই সাহায্য প্রার্থনা করি,'},
        {'ar': 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ', 'bn': 'আমাদেরকে সরল সঠিক পথ প্রদর্শন কর,'},
        {'ar': 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ', 'bn': 'তাদের পথ, যাদেরকে তুমি অনুগ্রহ দান করেছ, তাদের পথ নয় যারা ক্রোধ-নিপতিত ও পথভ্রষ্ট।'},
      ],
    ),
    SurahItem(
      number: 2,
      arabic: 'البقرة',
      banglaName: 'সূরা আল-বাকারা',
      meaning: 'গাভী',
      verses: 286,
      revelation: 'মাদানী',
      sampleVerses: [
        {'ar': 'الم ۝ ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ', 'bn': 'আলিফ-লাম-মীম। এটি এমন এক কিতাব যাতে কোনো সন্দেহ নেই; মুত্তাকীদের জন্য এটি পথনির্দেশ।'},
        {'ar': 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّمُ', 'bn': 'আল্লাহ—তিনি ছাড়া কোনো সত্য ইলাহ নেই; তিনি চিরঞ্জীব, সবকিছুর ধারক।'},
      ],
    ),
    SurahItem(
      number: 18,
      arabic: 'الكهف',
      banglaName: 'সূরা আল-কাহফ',
      meaning: 'গুহা',
      verses: 110,
      revelation: 'মাক্কী',
      sampleVerses: [
        {'ar': 'الْحَمْدُ لِلَّهِ الَّذِي أَنزَلَ عَلَىٰ عَبْدِهِ الْكِتَابَ', 'bn': 'সমস্ত প্রশংসা আল্লাহর, যিনি তাঁর বান্দার প্রতি কিতাব অবতীর্ণ করেছেন।'},
      ],
    ),
    SurahItem(
      number: 36,
      arabic: 'يس',
      banglaName: 'সূরা ইয়াসীন',
      meaning: 'ইয়াসীন',
      verses: 83,
      revelation: 'মাক্কী',
      sampleVerses: [
        {'ar': 'يس ۝ وَالْقُرْآنِ الْحَكِيمِ', 'bn': 'ইয়া-সীন। শপথ প্রজ্ঞাময় কুরআনের।'},
      ],
    ),
    SurahItem(
      number: 112,
      arabic: 'الإخلاص',
      banglaName: 'সূরা আল-ইখলাস',
      meaning: 'একত্ববাদ',
      verses: 4,
      revelation: 'মাক্কী',
      sampleVerses: [
        {'ar': 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ', 'bn': 'বলুন, তিনি আল্লাহ, এক ও অদ্বিতীয়। আল্লাহ অমুখাপেক্ষী।'},
      ],
    ),
  ];

  static const List<DuaItem> duas = [
    DuaItem(
      id: 'd1',
      category: 'সকাল-সন্ধ্যার যিকর',
      title: 'সকাল-সন্ধ্যার দোয়া',
      arabic: 'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ',
      banglaMeaning: 'হে আল্লাহ! আপনারই সাহায্যে আমরা সকালে উপনীত হয়েছি, আপনারই সাহায্যে সন্ধ্যায় উপনীত হয়েছি, আপনারই সাহায্যে আমরা জীবিত থাকি এবং আপনারই সাহায্যে মৃত্যুবরণ করি।',
      reference: 'তিরমিযী: ৩৩৯১',
    ),
    DuaItem(
      id: 'd2',
      category: 'দৈনন্দিন জীবন',
      title: 'ঘর থেকে বের হওয়ার দোয়া',
      arabic: 'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      banglaMeaning: 'আল্লাহর নামে বের হচ্ছি, আল্লাহর ওপর ভরসা করছি; আল্লাহ ছাড়া কোনো ক্ষমতা ও শক্তি নেই।',
      reference: 'আবু দাউদ: ৫০৯৫',
    ),
    DuaItem(
      id: 'd3',
      category: 'সালাত-নামাজ',
      title: 'নামাজ শেষে ইস্তিগফার',
      arabic: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّمُ وَأَتُوبُ إِلَيْهِ',
      banglaMeaning: 'আমি মহান আল্লাহর কাছে ক্ষমা প্রার্থনা করছি, যিনি ছাড়া কোনো সত্য ইলাহ নেই, যিনি চিরঞ্জীব ও সবকিছুর ধারক, এবং তাঁরই দিকে ফিরে যাচ্ছি।',
      reference: 'আবু দাউদ: ১৫১৭',
    ),
  ];
}

class AppStoreProvider extends InheritedNotifier<AppStore> {
  const AppStoreProvider({super.key, required AppStore store, required super.child}) : super(notifier: store);

  static AppStore of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppStoreProvider>();
    assert(provider != null, 'AppStoreProvider not found in context');
    return provider!.notifier!;
  }
}
