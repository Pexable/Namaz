import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'widgets_common.dart';

class AyatRef {
  final int surah;
  final int from;
  final int to;
  const AyatRef(this.surah, this.from, [int? end]) : to = end ?? from;

  String get label {
    final name = AppStore.surahs[surah - 1].banglaName;
    final range = from == to ? bnInt(from) : '${bnInt(from)}-${bnInt(to)}';
    return '$name: $range';
  }
}

/// রুকইয়ায় সাধারণত পঠিত আয়াত।
const List<AyatRef> ruqyahAyat = [
  AyatRef(1, 1, 7),
  AyatRef(2, 102),
  AyatRef(2, 255),
  AyatRef(2, 285, 286),
  AyatRef(7, 117, 122),
  AyatRef(10, 81, 82),
  AyatRef(20, 69),
  AyatRef(23, 115, 118),
  AyatRef(112, 1, 4),
  AyatRef(113, 1, 5),
  AyatRef(114, 1, 6),
];

/// কুরআনের দোয়া, প্রতিদিন একটি করে দেখানো হয়।
const List<AyatRef> quranDuas = [
  AyatRef(2, 201),
  AyatRef(3, 8),
  AyatRef(20, 114),
  AyatRef(25, 74),
  AyatRef(14, 40),
  AyatRef(17, 24),
  AyatRef(21, 87),
  AyatRef(3, 16),
  AyatRef(23, 118),
  AyatRef(7, 23),
  AyatRef(2, 286),
  AyatRef(28, 24),
  AyatRef(20, 25, 28),
  AyatRef(18, 10),
];

AyatRef duaOfDay(DateTime now) {
  final day = DateTime.utc(now.year, now.month, now.day)
      .difference(DateTime.utc(2026, 1, 1))
      .inDays;
  return quranDuas[day % quranDuas.length];
}

/// বান্ডেল করা সূরা ফাইল থেকে নির্দিষ্ট আয়াত দেখায়।
class AyatView extends StatefulWidget {
  final AyatRef ayat;
  const AyatView({super.key, required this.ayat});

  @override
  State<AyatView> createState() => _AyatViewState();
}

class _AyatViewState extends State<AyatView> {
  late Future<List<Map<String, dynamic>>> _future = _load();

  @override
  void didUpdateWidget(AyatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ayat.label != widget.ayat.label) _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final ref = widget.ayat;
    final number = ref.surah.toString().padLeft(3, '0');
    final raw = await rootBundle.loadString('assets/surahs/surah_$number.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return (data['verses'] as List)
        .cast<Map<String, dynamic>>()
        .where((v) => (v['ayah'] as int) >= ref.from && (v['ayah'] as int) <= ref.to)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      title: widget.ayat.label,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('আয়াত লোড করা যায়নি');
          final verses = snapshot.data;
          if (verses == null) return const LinearProgressIndicator();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final v in verses) ...[
                Text(
                  v['arabic'] as String,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize: 22, height: 1.9),
                ),
                const SizedBox(height: 8),
                Text(v['bangla'] as String, style: const TextStyle(height: 1.5)),
                const SizedBox(height: 12),
              ],
              const Text(
                'আরবি: Tanzil.net • অনুবাদ: Rowwad Translation Center, QuranEnc.com (v1.1.2)',
                style: TextStyle(color: AppTheme.muted, fontSize: 10),
              ),
            ],
          );
        },
      ),
    );
  }
}

class AyatListScreen extends StatelessWidget {
  final String title;
  final List<AyatRef> items;
  const AyatListScreen({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) => AyatView(ayat: items[i]),
        ),
      ),
    );
  }
}
