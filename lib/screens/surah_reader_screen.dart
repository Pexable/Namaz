import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class SurahReaderScreen extends StatefulWidget {
  final SurahItem surah;
  const SurahReaderScreen({super.key, required this.surah});

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  late final Future<List<Map<String, dynamic>>> _verses = _loadVerses();

  Future<List<Map<String, dynamic>>> _loadVerses() async {
    final number = widget.surah.number.toString().padLeft(3, '0');
    final raw = await rootBundle.loadString('assets/surahs/surah_$number.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return (data['verses'] as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    final surah = widget.surah;
    final store = AppStoreProvider.of(context);
    final bookmarked = store.bookmarkedSurahs.contains(surah.number);

    return Scaffold(
      appBar: AppBar(
        title: Text(surah.banglaName),
        actions: [
          IconButton(
            onPressed: () => store.toggleSurahBookmark(surah.number),
            icon: Icon(
              bookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: AppTheme.mint,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _verses,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('সূরা লোড করা যায়নি'));
            }
            final verses = snapshot.data;
            if (verses == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: verses.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${surah.arabic} • ${surah.meaning} • ${surah.revelation} • ${bnInt(surah.verses)} আয়াত\n'
                      'আরবি: Tanzil.net\n'
                      'অনুবাদ: Rowwad Translation Center, QuranEnc.com (v1.1.2)',
                      style: const TextStyle(color: AppTheme.muted),
                    ),
                  );
                }
                final verse = verses[index - 1];
                final ayahNo = verse['ayah'] as int;
                final arabic = verse['arabic'] as String;
                final bangla = verse['bangla'] as String;
                final footnote = (verse['footnote'] as String?) ?? '';
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'আয়াত: ${bnInt(ayahNo)}',
                            style: const TextStyle(
                              color: AppTheme.mint,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              store.setLastRead(
                                '${surah.banglaName} • আয়াত ${bnInt(ayahNo)}',
                                bangla,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('সর্বশেষ পঠিত হিসেবে সংরক্ষিত হয়েছে'),
                                ),
                              );
                            },
                            child: const Text('সর্বশেষ পঠিত সেট করুন'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        arabic,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(fontSize: 23, height: 1.9),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        bangla,
                        style: const TextStyle(fontSize: 15, height: 1.5),
                      ),
                      if (footnote.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          footnote,
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
