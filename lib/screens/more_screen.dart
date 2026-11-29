
import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'location_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'আরও ও সেটিংস',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Settings Section
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: AppTheme.mint,
                ),
                title: const Text('অবস্থান ও মাজহাব'),
                subtitle: Text('${store.cityName} • ${store.madhhab}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LocationScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),

              SwitchListTile(
                secondary: const Icon(
                  Icons.alarm,
                  color: AppTheme.mint,
                ),
                title: const Text('দৈনিক রিমাইন্ডার'),
                value: store.dailyReminder,
                onChanged: (_) => store.toggleSetting('daily'),
              ),
              const Divider(height: 1),

              SwitchListTile(
                secondary: const Icon(
                  Icons.notifications_active_outlined,
                  color: AppTheme.mint,
                ),
                title: const Text('দুরুদ রিমাইন্ডার'),
                value: store.duroodReminder,
                onChanged: (_) => store.toggleSetting('durood'),
              ),
              const Divider(height: 1),

              SwitchListTile(
                secondary: const Icon(
                  Icons.history,
                  color: AppTheme.mint,
                ),
                title: const Text('ইস্তিগফার রিমাইন্ডার'),
                value: store.istighfarReminder,
                onChanged: (_) => store.toggleSetting('istighfar'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Saved Information Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'সংরক্ষিত তথ্য',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'বুকমার্ক করা সূরা: ${bnInt(store.bookmarkedSurahs.length)}টি',
                style: const TextStyle(color: AppTheme.muted),
              ),

              Text(
                'বুকমার্ক করা দোয়া: ${bnInt(store.bookmarkedDuas.length)}টি',
                style: const TextStyle(color: AppTheme.muted),
              ),

              const SizedBox(height: 8),

              const Text(
                'নূর ডেইলি • ভার্সন ১.০.০',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Developer Information Section
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'নির্মাতা ও পরিচিতি',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              SizedBox(height: 8),

              Text(
                'সরদার মোহাম্মদ ফাহিম হাবিব মোবাশশির',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.mint,
                ),
              ),

              SizedBox(height: 4),

              Text(
                'বিএসএস শিক্ষার্থী • স্বশিক্ষিত প্রোগ্রামার ও এম্বেডেড/রোবটিক্স নির্মাতা • সাতক্ষীরা, বাংলাদেশ',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}
