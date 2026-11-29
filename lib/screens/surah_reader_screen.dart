import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class SurahReaderScreen extends StatelessWidget {
  final SurahItem surah;
  const SurahReaderScreen({super.key, required this.surah});

  @override
  Widget build(BuildContext context) {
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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${surah.arabic} • ${surah.meaning} • ${surah.revelation} • ${bnInt(surah.verses)} আয়াত',
                style: const TextStyle(color: AppTheme.muted),
              ),
            ),
            const SizedBox(height: 14),
            ...List.generate(surah.sampleVerses.length, (idx) {
              final verse = surah.sampleVerses[idx];
              final ayahNo = idx + 1;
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
                          'আয়াত: ${bnInt(ayahNo)}',
                          style: const TextStyle(
                            color: AppTheme.mint,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            store.setLastRead(
                              '${surah.banglaName} • আয়াত ${bnInt(ayahNo)}',
                              verse.bn,
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('সর্বশেষ পঠিত হিসেবে সংরক্ষিত হয়েছে'),
                              ),
                            );
                          },
                          child: const Text('সর্বশেষ পঠিত সেট করুন'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      verse.ar,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 23, height: 1.7),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      verse.bn,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
