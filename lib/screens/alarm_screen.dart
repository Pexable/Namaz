import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../data/islamic.dart';
import '../theme/app_theme.dart';
import 'widgets_common.dart';

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final now = DateTime.now();
    final today = store.computePrayers(now);
    final tomorrow =
        store.computePrayers(DateTime(now.year, now.month, now.day + 1, 12));
    // পার হয়ে যাওয়া ওয়াক্তের জন্য আগামীকালের সময়
    final items = <({String name, DateTime time})>[
      for (var i = 0; i < today.prayers.length; i++)
        (
          name: today.prayers[i].name,
          time: today.prayers[i].start.isAfter(now)
              ? today.prayers[i].start
              : tomorrow.prayers[i].start,
        ),
    ];
    final fajr = items.first.time;
    items.add((name: 'সাহরি (ফজরের ৪৫ মিনিট আগে)', time: fajr.subtract(const Duration(minutes: 45))));

    return Scaffold(
      appBar: AppBar(title: const Text('অ্যালার্ম')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AppCard(
              child: Text(
                'চাপ দিলে ফোনের ঘড়ি অ্যাপে এই সময়ে অ্যালার্ম খুলবে। ওয়াক্তের সময় প্রতিদিন একটু বদলায়, তাই কয়েক দিন পরপর নতুন করে দিন।',
                style: TextStyle(color: AppTheme.muted),
              ),
            ),
            ...items.map(
              (item) => Card(
                color: AppTheme.surface,
                child: ListTile(
                  leading: const Icon(Icons.alarm, color: AppTheme.mint),
                  title: Text(item.name),
                  subtitle: Text(clock(item.time)),
                  trailing: const Icon(Icons.add_alarm),
                  onTap: () async {
                    final ok = await openSystemAlarm(item.time, item.name);
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('ঘড়ি অ্যাপ খোলা যায়নি')),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
