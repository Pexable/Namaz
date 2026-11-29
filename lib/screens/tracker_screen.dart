import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../data/islamic.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'quran_screen.dart';
import 'widgets_common.dart';

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('আমল ট্র্যাকার')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              title: 'আজ ${bnInt(store.trackerPercent)}% সম্পন্ন',
              child: LinearProgressIndicator(
                value: store.trackerPercent / 100,
                minHeight: 10,
                color: AppTheme.mint,
                backgroundColor: Colors.white12,
              ),
            ),
            AppCard(
              title: 'পাঁচ ওয়াক্ত',
              child: Wrap(
                spacing: 8,
                children: store.waqtDone.entries
                    .map((e) => FilterChip(
                          label: Text(e.key),
                          selected: e.value,
                          onSelected: (_) => store.toggleWaqt(e.key),
                        ))
                    .toList(),
              ),
            ),
            AmalCard(
              onStartQuran: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const Scaffold(body: SafeArea(child: QuranScreen())),
                ),
              ),
            ),
            AppCard(
              title: 'গত ৭ দিন',
              child: Column(
                children: [
                  for (var i = 1; i <= 7; i++)
                    _day(DateTime(now.year, now.month, now.day - i), store),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _day(DateTime date, AppStore store) {
    final percent = store.history[AppStore.dayKey(date)] ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(weekdayNames[date.weekday - 1])),
          Expanded(
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 7,
              color: AppTheme.mint,
              backgroundColor: Colors.white12,
            ),
          ),
          const SizedBox(width: 10),
          Text('${bnInt(percent)}%'),
        ],
      ),
    );
  }
}
