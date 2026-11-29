import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

class SurahItem {
  final int number;
  final String arabic;
  final String banglaName;
  final String meaning;
  final int verses;
  final String revelation;
  final String sampleArabic;
  final String sampleBangla;

  const SurahItem({
    required this.number,
    required this.arabic,
    required this.banglaName,
    required this.meaning,
    required this.verses,
    required this.revelation,
    required this.sampleArabic,
    required this.sampleBangla,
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

class AppStore extends ChangeNotifier {
  final Map<String, bool> waqtDone = {
    'ফজর': true,
    'যোহর': true,
    'আসর': true,
    'মাগরিব': false,
    'ইশা': false,
  };

  int get completedWaqtCount => waqtDone.values.where((v) => v).length;
  double get amalProgress => completedWaqtCount / 5.0;

  int tasbihCount = 0;
  int tasbihTarget = 33;
  String selectedDhikr = 'সুবহানাল্লাহ';

  final List<String> dhikrOptions = [
    'সুবহানাল্লাহ',
    'আলহামদুলিল্লাহ',
    'আল্লাহু আকবার',
    'আস্তাগফিরুল্লাহ',
    'লা ইলাহা ইল্লাল্লাহ',
  ];

  String lastReadTitle = 'সূরা আল-ফাতিহা • আয়াত ১';
  String lastReadSubtitle = 'আলহামদু লিল্লাহি রাব্বিল আলামীন';
  final Set<int> bookmarkedSurahs = {1};
  final Set<String> bookmarkedDuas = {};

  String cityName = 'যশোর, বাংলাদেশ';
  String madhhab = 'হানাফী';
  bool dailyReminder = true;
  bool duroodReminder = true;
  bool istighfarReminder = false;

  File get _stateFile {
    final dir = Directory.systemTemp;
    return File('${dir.path}/noor_daily_state.json');
  }

  Future<void> loadFromDisk() async {
    try {
      if (!await _stateFile.exists()) return;
      final raw = await _stateFile.readAsString();
      final data = jsonDecode(raw) as Map<String, dynamic>;

      if (data['waqtDone'] is Map) {
        final savedWaqt = Map<String, dynamic>.from(data['waqtDone'] as Map);
        for (final key in waqtDone.keys) {
          if (savedWaqt[key] is bool) {
            waqtDone[key] = savedWaqt[key] as bool;
          }
        }
      }
      if (data['tasbihCount'] is int) tasbihCount = data['tasbihCount'] as int;
      if (data['tasbihTarget'] is int) tasbihTarget = data['tasbihTarget'] as int;
      if (data['selectedDhikr'] is String) selectedDhikr = data['selectedDhikr'] as String;
      if (data['lastReadTitle'] is String) lastReadTitle = data['lastReadTitle'] as String;
      if (data['lastReadSubtitle'] is String) lastReadSubtitle = data['lastReadSubtitle'] as String;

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

      if (data['cityName'] is String) cityName = data['cityName'] as String;
      if (data['madhhab'] is String) madhhab = data['madhhab'] as String;
      if (data['dailyReminder'] is bool) dailyReminder = data['dailyReminder'] as bool;
      if (data['duroodReminder'] is bool) duroodReminder = data['duroodReminder'] as bool;
      if (data['istighfarReminder'] is bool) istighfarReminder = data['istighfarReminder'] as bool;

      notifyListeners();
    } catch (_) {}
  }

  Future<void> saveToDisk() async {
    try {
      final payload = {
        'waqtDone': waqtDone,
        'tasbihCount': tasbihCount,
        'tasbihTarget': tasbihTarget,
        'selectedDhikr': selectedDhikr,
        'lastReadTitle': lastReadTitle,
        'lastReadSubtitle': lastReadSubtitle,
        'bookmarkedSurahs': bookmarkedSurahs.toList(),
        'bookmarkedDuas': bookmarkedDuas.toList(),
        'cityName': cityName,
        'madhhab': madhhab,
        'dailyReminder': dailyReminder,
        'duroodReminder': duroodReminder,
        'istighfarReminder': istighfarReminder,
      };
      await _stateFile.writeAsString(jsonEncode(payload));
    } catch (_) {}
  }

  void toggleWaqt(String name) {
    if (!waqtDone.containsKey(name)) return;
    waqtDone[name] = !(waqtDone[name] ?? false);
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

  void setDhikr(String dhikr) {
    selectedDhikr = dhikr;
    notifyListeners();
    saveToDisk();
  }

  void setLastRead(String title, String subtitle) {
    lastReadTitle = title;
    lastReadSubtitle = subtitle;
    notifyListeners();
    saveToDisk();
  }

  void toggleSurahBookmark(int surahNumber) {
    if (bookmarkedSurahs.contains(surahNumber)) {
      bookmarkedSurahs.remove(surahNumber);
    } else {
      bookmarkedSurahs.add(surahNumber);
    }
    notifyListeners();
    saveToDisk();
  }

  void toggleDuaBookmark(String duaId) {
    if (bookmarkedDuas.contains(duaId)) {
      bookmarkedDuas.remove(duaId);
    } else {
      bookmarkedDuas.add(duaId);
    }
    notifyListeners();
    saveToDisk();
  }

  void updateLocation(String city, String school) {
    cityName = city;
    madhhab = school;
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

  static const List<List<dynamic>> _rawSurahs = [
    [1, 'الفاتحة', 'আল-ফাতিহা', 'সূচনা', 7, 'মাক্কী'],
    [2, 'البقرة', 'আল-বাকারা', 'গাভী', 286, 'মাদানী'],
    [3, 'آل عمران', 'আলে ইমরান', 'ইমরানের পরিবার', 200, 'মাদানী'],
    [4, 'النساء', 'আন-নিসা', 'নারী', 176, 'মাদানী'],
    [5, 'المائدة', 'আল-মায়িদাহ', 'খাদ্য পরিবেশিত টেবিল', 120, 'মাদানী'],
    [6, 'الأنعام', 'আল-আনআম', 'গবাদি পশু', 165, 'মাক্কী'],
    [7, 'الأعراف', 'আল-আরাফ', 'উঁচু স্থান', 206, 'মাক্কী'],
    [8, 'الأنفال', 'আল-আনফাল', 'যুদ্ধলব্ধ সম্পদ', 75, 'মাদানী'],
    [9, 'التوبة', 'আত-তাওবাহ', 'অনুশোচনা', 129, 'মাদানী'],
    [10, 'يونس', 'ইউনুস', 'নবী ইউনুস', 109, 'মাক্কী'],
    [11, 'هود', 'হুদ', 'নবী হুদ', 123, 'মাক্কী'],
    [12, 'يوسف', 'ইউসুফ', 'নবী ইউসুফ', 111, 'মাক্কী'],
    [13, 'الرعد', 'আর-রাদ', 'বজ্রধ্বনি', 43, 'মাদানী'],
    [14, 'إبراهيم', 'ইবরাহীম', 'নবী ইবরাহীম', 52, 'মাক্কী'],
    [15, 'الحجر', 'আল-হিজর', 'পাথুরে ভূমি', 99, 'মাক্কী'],
    [16, 'النحل', 'আন-নাহল', 'মৌমাছি', 128, 'মাক্কী'],
    [17, 'الإسراء', 'আল-ইসরা', 'রাত্রি ভ্রমণ', 111, 'মাক্কী'],
    [18, 'الكهف', 'আল-কাহফ', 'গুহা', 110, 'মাক্কী'],
    [19, 'مريم', 'মারইয়াম', 'মারইয়াম', 98, 'মাক্কী'],
    [20, 'طه', 'ত্ব-হা', 'ত্ব-হা', 135, 'মাক্কী'],
    [21, 'الأنبياء', 'আল-আম্বিয়া', 'নবীগণ', 112, 'মাক্কী'],
    [22, 'الحج', 'আল-হজ্জ', 'হজ্জ', 78, 'মাদানী'],
    [23, 'المؤمنون', 'আল-মু’মিনূন', 'বিশ্বাসীগণ', 118, 'মাক্কী'],
    [24, 'النور', 'আন-নূর', 'আলো', 64, 'মাদানী'],
    [25, 'الفرقان', 'আল-ফুরকান', 'সত্য-মিথ্যার পার্থক্যকারী', 77, 'মাক্কী'],
    [26, 'الشعراء', 'আশ-শুআরা', 'কবিগণ', 227, 'মাক্কী'],
    [27, 'النمل', 'আন-নামল', 'পিপীলিকা', 93, 'মাক্কী'],
    [28, 'القصص', 'আল-কাসাস', 'ঘটনা', 88, 'মাক্কী'],
    [29, 'العنكبوت', 'আল-আনকাবূত', 'মাকড়সা', 69, 'মাক্কী'],
    [30, 'الروم', 'আর-রূম', 'রোমান জাতি', 60, 'মাক্কী'],
    [31, 'لقمان', 'লুকমান', 'হাকীম লুকমান', 34, 'মাক্কী'],
    [32, 'السجدة', 'আস-সাজদাহ', 'সিজদাহ', 30, 'মাক্কী'],
    [33, 'الأحزاب', 'আল-আহযাব', 'জোটসমূহ', 73, 'মাদানী'],
    [34, 'سبأ', 'সাবা', 'সাবা গোত্র', 54, 'মাক্কী'],
    [35, 'فاطر', 'ফাতির', 'স্রষ্টা', 45, 'মাক্কী'],
    [36, 'يس', 'ইয়াসীন', 'ইয়াসীন', 83, 'মাক্কী'],
    [37, 'الصافات', 'আস-সাফফাত', 'সারিবদ্ধভাবে দাঁড়ানো', 182, 'মাক্কী'],
    [38, 'ص', 'সোয়াদ', 'সোয়াদ', 88, 'মাক্কী'],
    [39, 'الزمر', 'আয-যুমার', 'দলবদ্ধ জনতা', 75, 'মাক্কী'],
    [40, 'غافر', 'গাফির', 'ক্ষমাশীল', 85, 'মাক্কী'],
    [41, 'فصلت', 'ফুসসিলাত', 'স্পষ্ট বিবৃত', 54, 'মাক্কী'],
    [42, 'الشورى', 'আশ-শূরা', 'পরামর্শ', 53, 'মাক্কী'],
    [43, 'الزخرف', 'আয-যুখরুফ', 'সোনালী অলংকার', 89, 'মাক্কী'],
    [44, 'الدخان', 'আদ-দুখান', 'ধোঁয়া', 59, 'মাক্কী'],
    [45, 'الجاثية', 'আল-জাসিয়াহ', 'নতজানু', 37, 'মাক্কী'],
    [46, 'الأحقاف', 'আল-আহকাফ', 'বালুকাময় পাহাড়', 35, 'মাক্কী'],
    [47, 'محمد', 'মুহাম্মাদ', 'মুহাম্মাদ ﷺ', 38, 'মাদানী'],
    [48, 'الفتح', 'আল-ফাতহ', 'বিজয়', 29, 'মাদানী'],
    [49, 'الحجرات', 'আল-হুজুরাত', 'বাসকক্ষসমূহ', 18, 'মাদানী'],
    [50, 'ق', 'ক্বাফ', 'ক্বাফ', 45, 'মাক্কী'],
    [51, 'الذاريات', 'আয-যারিয়াত', 'বিক্ষেপণকারী বাতাস', 60, 'মাক্কী'],
    [52, 'الطور', 'আত-তূর', 'তূর পর্বত', 49, 'মাক্কী'],
    [53, 'النجم', 'আন-নাজম', 'তারকা', 62, 'মাক্কী'],
    [54, 'القمر', 'আল-ক্বামার', 'চন্দ্র', 55, 'মাক্কী'],
    [55, 'الرحمن', 'আর-রাহমান', 'পরম করুণাময়', 78, 'মাদানী'],
    [56, 'الواقعة', 'আল-ওয়াকিয়াহ', 'নিশ্চিত ঘটনা', 96, 'মাক্কী'],
    [57, 'الحديد', 'আল-হাদীদ', 'লোহা', 29, 'মাদানী'],
    [58, 'المجادلة', 'আল-মুজাদালাহ', 'তর্ক-বিতর্ক', 22, 'মাদানী'],
    [59, 'الحشر', 'আল-হাশর', 'সমাবেশ', 24, 'মাদানী'],
    [60, 'الممتحنة', 'আল-মুমতাহিনাহ', 'পরীক্ষিত নারী', 13, 'মাদানী'],
    [61, 'الصف', 'আস-সফ', 'সারিবদ্ধ বাহিনী', 14, 'মাদানী'],
    [62, 'الجمعة', 'আল-জুমুআহ', 'শুক্রবার', 11, 'মাদানী'],
    [63, 'المنافقون', 'আল-মুনাফিকূন', 'কপট বিশ্বাসীগণ', 11, 'মাদানী'],
    [64, 'التغابن', 'আত-তাগাবুন', 'প্রতারণা উন্মোচন', 18, 'মাদানী'],
    [65, 'الطلاق', 'আত-তালাক', 'তালাক', 12, 'মাদানী'],
    [66, 'التحريم', 'আত-তাহরীম', 'নিষিদ্ধকরণ', 12, 'মাদানী'],
    [67, 'الملك', 'আল-মুলক', 'সার্বভৌমত্ব', 30, 'মাক্কী'],
    [68, 'القلم', 'আল-কালাম', 'কলম', 52, 'মাক্কী'],
    [69, 'الحاقة', 'আল-হাক্কাহ', 'নিশ্চিত সত্য', 52, 'মাক্কী'],
    [70, 'المعارج', 'আল-মাআরিজ', 'উন্নয়নের সোপান', 44, 'মাক্কী'],
    [71, 'نوح', 'নূহ', 'নবী নূহ', 28, 'মাক্কী'],
    [72, 'الجن', 'আল-জিন', 'জিন জাতি', 28, 'মাক্কী'],
    [73, 'المزمل', 'আল-মুযযাম্মিল', 'বস্ত্রাবৃত', 20, 'মাক্কী'],
    [74, 'المدثر', 'আল-মুদ্দাসসির', 'চাদরাবৃত', 56, 'মাক্কী'],
    [75, 'القيامة', 'আল-ক্বিয়ামাহ', 'পুনরুত্থান', 40, 'মাক্কী'],
    [76, 'الإنسان', 'আল-ইনসান', 'মানুষ', 31, 'মাদানী'],
    [77, 'المرسلات', 'আল-মুরসালাত', 'প্রেরিত ফেরেশতাগণ', 50, 'মাক্কী'],
    [78, 'النبأ', 'আন-নাবা', 'মহাসংবাদ', 40, 'মাক্কী'],
    [79, 'النازعات', 'আন-নাযিআত', 'প্রবলভাবে আকর্ষণকারী', 46, 'মাক্কী'],
    [80, 'عبس', 'আবাসা', 'ভ্রু কুঞ্চিত করলেন', 42, 'মাক্কী'],
    [81, 'التكوير', 'আত-তাকভীর', 'অন্ধকারাচ্ছন্ন হওয়া', 29, 'মাক্কী'],
    [82, 'الإنفطار', 'আল-ইনফিতার', 'বিদীর্ণ হওয়া', 19, 'মাক্কী'],
    [83, 'المطففين', 'আল-মুতাফফিফীন', 'মাপে কম দেওয়া', 36, 'মাক্কী'],
    [84, 'الإنشقاق', 'আল-ইনশিকাক', 'বিদীর্ণ হওয়া', 25, 'মাক্কী'],
    [85, 'البروج', 'আল-বুরূজ', 'নক্ষত্রপুঞ্জ', 22, 'মাক্কী'],
    [86, 'الطارق', 'আত-তারিক্ব', 'রাতের আগন্তুক', 17, 'মাক্কী'],
    [87, 'الأعلى', 'আল-আ’লা', 'সর্বোচ্চ', 19, 'মাক্কী'],
    [88, 'الغاشية', 'আল-গাশিয়াহ', 'আচ্ছন্নকারী ঘটনা', 26, 'মাক্কী'],
    [89, 'الفجر', 'আল-ফাজর', 'প্রভাত', 30, 'মাক্কী'],
    [90, 'البلد', 'আল-বালাদ', 'নগরী', 20, 'মাক্কী'],
    [91, 'الشمس', 'আশ-শামস', 'সূর্য', 15, 'মাক্কী'],
    [92, 'الليل', 'আল-লাইল', 'রাত্রি', 21, 'মাক্কী'],
    [93, 'الضحى', 'আদ-দুহা', 'পূর্বাহ্নের আলো', 11, 'মাক্কী'],
    [94, 'الشرح', 'আশ-শারহ', 'বক্ষ প্রশস্তকরণ', 8, 'মাক্কী'],
    [95, 'التين', 'আত-তীন', 'ডুমুর বা আঞ্জীর', 8, 'মাক্কী'],
    [96, 'العلق', 'আল-আলাক', 'জমাট রক্তপিণ্ড', 19, 'মাক্কী'],
    [97, 'القدر', 'আল-ক্বদর', 'মহিমান্বিত রজনী', 5, 'মাক্কী'],
    [98, 'البينة', 'আল-বাইয়িনাহ', 'স্পষ্ট প্রমাণ', 8, 'মাদানী'],
    [99, 'الزلزلة', 'আয-যিলযালাহ', 'প্রবল কম্পন', 8, 'মাদানী'],
    [100, 'العاديات', 'আল-আদিয়াত', 'দ্রুতগামী অশ্বরাজি', 11, 'মাক্কী'],
    [101, 'القارعة', 'আল-ক্বারিআহ', 'মহাসংকট', 11, 'মাক্কী'],
    [102, 'التكاثر', 'আত-তাকাসুর', 'প্রাচুর্যের প্রতিযোগিতা', 8, 'মাক্কী'],
    [103, 'العصر', 'আল-আসর', 'সময়', 3, 'মাক্কী'],
    [104, 'الهمزة', 'আল-হুমাযাহ', 'পরনিন্দাকারী', 9, 'মাক্কী'],
    [105, 'الفيل', 'আল-ফীল', 'হস্তী', 5, 'মাক্কী'],
    [106, 'قريش', 'কুরাইশ', 'কুরাইশ গোত্র', 4, 'মাক্কী'],
    [107, 'الماعون', 'আল-মাঊন', 'নিত্যপ্রয়োজনীয় সামগ্রী', 7, 'মাক্কী'],
    [108, 'الكوثر', 'আল-কাওসার', 'প্রচুর কল্যাণ', 3, 'মাক্কী'],
    [109, 'الكافرون', 'আল-কাফিরূন', 'অবিশ্বাসীগণ', 6, 'মাক্কী'],
    [110, 'النصر', 'আন-নাসর', 'সাহায্য', 3, 'মাদানী'],
    [111, 'المسد', 'আল-মাসাদ', 'খেজুরের আঁশ', 5, 'মাক্কী'],
    [112, 'الإخلاص', 'আল-ইখলাস', 'একত্ববাদ', 4, 'মাক্কী'],
    [113, 'الفلق', 'আল-ফালাক', 'ঊষাকাল', 5, 'মাক্কী'],
    [114, 'الناس', 'আন-নাস', 'মানবজাতি', 6, 'মাক্কী'],
  ];

  static final List<SurahItem> surahs = _rawSurahs.map((r) {
    final no = r[0] as int;
    final ar = r[1] as String;
    final bnName = r[2] as String;
    final meaning = r[3] as String;
    final verses = r[4] as int;
    final rev = r[5] as String;
    return SurahItem(
      number: no,
      arabic: ar,
      banglaName: bnName,
      meaning: meaning,
      verses: verses,
      revelation: rev,
      sampleArabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ • $ar',
      sampleBangla: 'সূরা $bnName ($meaning) — মোট আয়াত $verses, নাযিলের স্থান: $rev।',
    );
  }).toList();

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
    DuaItem(
      id: 'd4',
      category: 'সাওম',
      title: 'ইফতারের দোয়া',
      arabic: 'اللَّهُمَّ إِنِّي لَكَ صُمْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ',
      banglaMeaning: 'হে আল্লাহ! আমি আপনারই সন্তুষ্টির জন্য রোজা রেখেছি এবং আপনারই দেওয়া রিযিক দিয়ে ইফতার করছি।',
      reference: 'আবু দাউদ: ২৩৫৮',
    ),
    DuaItem(
      id: 'd5',
      category: 'কুরআন থেকে',
      title: 'উত্তম জীবন ও ক্ষমার দোয়া',
      arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      banglaMeaning: 'হে আমাদের রব! আমাদের দুনিয়াতে কল্যাণ দিন এবং আখিরাতেও কল্যাণ দিন, আর আমাদের জাহান্নামের আগুন থেকে রক্ষা করুন।',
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
    final provider = context.dependOnInheritedWidgetOfExactType<AppStoreProvider>();
    assert(provider != null, 'AppStoreProvider not found in context');
    return provider!.notifier!;
  }
}
