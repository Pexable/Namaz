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
  // ৫ ওয়াক্ত নামাজ / আমল ট্র্যাকার
  final Map<String, bool> waqtDone = {
    'ফজর': true,
    'যোহর': true,
    'আসর': true,
    'মাগরিব': false,
    'ইশা': false,
  };

  int get completedWaqtCount => waqtDone.values.where((v) => v).length;
  double get amalProgress => completedWaqtCount / 5.0;

  void toggleWaqt(String name) {
    if (!waqtDone.containsKey(name)) return;
    waqtDone[name] = !(waqtDone[name] ?? false);
    notifyListeners();
  }

  // ডিজিটাল তাসবিহ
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

  void incrementTasbih() {
    tasbihCount++;
    notifyListeners();
  }

  void resetTasbih() {
    tasbihCount = 0;
    notifyListeners();
  }

  void setTasbihTarget(int target) {
    tasbihTarget = target;
    notifyListeners();
  }

  void setDhikr(String dhikr) {
    selectedDhikr = dhikr;
    notifyListeners();
  }

  // সর্বশেষ পঠিত ও বুকমার্ক
  String lastReadTitle = 'সূরা আল-ফাতিহা • আয়াত ১';
  String lastReadSubtitle = 'আলহামদু লিল্লাহি রাব্বিল আলামীন';
  final Set<int> bookmarkedSurahs = {1};
  final Set<String> bookmarkedDuas = {};

  void setLastRead(String title, String subtitle) {
    lastReadTitle = title;
    lastReadSubtitle = subtitle;
    notifyListeners();
  }

  void toggleSurahBookmark(int surahNumber) {
    if (bookmarkedSurahs.contains(surahNumber)) {
      bookmarkedSurahs.remove(surahNumber);
    } else {
      bookmarkedSurahs.add(surahNumber);
    }
    notifyListeners();
  }

  void toggleDuaBookmark(String duaId) {
    if (bookmarkedDuas.contains(duaId)) {
      bookmarkedDuas.remove(duaId);
    } else {
      bookmarkedDuas.add(duaId);
    }
    notifyListeners();
  }

  // সেটিংস ও রিমাইন্ডার
  String cityName = 'যশোর, বাংলাদেশ';
  String madhhab = 'হানাফী';
  bool dailyReminder = true;
  bool duroodReminder = true;
  bool istighfarReminder = false;

  void updateLocation(String city, String school) {
    cityName = city;
    madhhab = school;
    notifyListeners();
  }

  void toggleSetting(String key) {
    if (key == 'daily') dailyReminder = !dailyReminder;
    if (key == 'durood') duroodReminder = !duroodReminder;
    if (key == 'istighfar') istighfarReminder = !istighfarReminder;
    notifyListeners();
  }

  static const List<SurahItem> surahs = [
    SurahItem(
      number: 1,
      arabic: 'الفاتحة',
      banglaName: 'আল-ফাতিহা',
      meaning: 'সূচনা',
      verses: 7,
      revelation: 'মাক্কী',
      sampleArabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      sampleBangla: 'পরম করুণাময় অসীম দয়ালু আল্লাহর নামে। সমস্ত প্রশংসা আল্লাহর, যিনি বিশ্বজগতের পালনকর্তা।',
    ),
    SurahItem(
      number: 2,
      arabic: 'البقرة',
      banglaName: 'আল-বাকারা',
      meaning: 'গাভী',
      verses: 286,
      revelation: 'মাদানী',
      sampleArabic: 'الم ۝ ذَٰلِكَ الْكِتَابُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ',
      sampleBangla: 'আলিফ-লাম-মীম। এটি এমন এক কিতাব যাতে কোনো সন্দেহ নেই; মুত্তাকীদের জন্য এটি পথনির্দেশ।',
    ),
    SurahItem(
      number: 3,
      arabic: 'آل عمران',
      banglaName: 'আলে ইমরান',
      meaning: 'ইমরানের পরিবার',
      verses: 200,
      revelation: 'মাদানী',
      sampleArabic: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّمُ',
      sampleBangla: 'আল্লাহ—তিনি ছাড়া কোনো সত্য ইলাহ নেই; তিনি চিরঞ্জীব, সবকিছুর ধারক।',
    ),
    SurahItem(
      number: 18,
      arabic: 'الكهف',
      banglaName: 'আল-কাহফ',
      meaning: 'গুহা',
      verses: 110,
      revelation: 'মাক্কী',
      sampleArabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَنزَلَ عَلَىٰ عَبْدِهِ الْكِتَابَ',
      sampleBangla: 'সমস্ত প্রশংসা আল্লাহর, যিনি তাঁর বান্দার প্রতি কিতাব অবতীর্ণ করেছেন।',
    ),
    SurahItem(
      number: 36,
      arabic: 'يس',
      banglaName: 'সূরা ইয়াসীন',
      meaning: 'ইয়াসীন',
      verses: 83,
      revelation: 'মাক্কী',
      sampleArabic: 'يس ۝ وَالْقُرْآنِ الْحَكِيمِ',
      sampleBangla: 'ইয়া-সীন। শপথ প্রজ্ঞাময় কুরআনের।',
    ),
    SurahItem(
      number: 67,
      arabic: 'الملك',
      banglaName: 'আল-মুলক',
      meaning: 'সার্বভৌমত্ব',
      verses: 30,
      revelation: 'মাক্কী',
      sampleArabic: 'تَبَارَكَ الَّذِي بِيَدِهِ الْمُلْكُ وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      sampleBangla: 'কত বরকতময় তিনি, যাঁর হাতে সর্বময় কর্তৃত্ব; আর তিনি সবকিছুর ওপর সর্বশক্তিমান।',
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
