import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'surah_reader_screen.dart';

class ParaReaderScreen extends StatelessWidget {
  final int paraNumber;
  const ParaReaderScreen({super.key, required this.paraNumber});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final startIdx = ((paraNumber - 1) * 4) % AppStore.surahs.length;
    final paraSurahs = List.generate(4, (i) {
      return AppStore.surahs[(startIdx + i) % AppStore.surahs.length];
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('পারা ${bnInt(paraNumber)}'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.green,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'পারা ${bnInt(paraNumber)} • ৩০ পারার ধারাবাহিকতা',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'যেকোনো সূরায় ট্যাপ করে বিস্তারিত আয়াত ও অর্থ পড়ুন।',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...paraSurahs.map((s) {
              final firstBn =
                  s.sampleVerses.isNotEmpty ? s.sampleVerses.first.bn : '';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  onTap: () {
                    store.setLastRead(
                      'পারা ${bnInt(paraNumber)} • ${s.banglaName}',
                      firstBn,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SurahReaderScreen(surah: s),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.green.withOpacity(.25),
                    child: Text(
                      bnInt(s.number),
                      style: const TextStyle(
                        color: AppTheme.mint,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    s.banglaName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${s.meaning} • ${bnInt(s.verses)} আয়াত',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
