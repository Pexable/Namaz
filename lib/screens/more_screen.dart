import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  void _editLocation(BuildContext context, AppStore store) {
    final cityCtrl = TextEditingController(text: store.cityName);
    String school = store.madhhab;

    showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: const Text('শহর ও মাজহাব'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: cityCtrl,
                decoration: const InputDecoration(labelText: 'শহর / এলাকা'),
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: school,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'হানাফী', child: Text('হানাফী')),
                  DropdownMenuItem(value: 'শাফেয়ী', child: Text('শাফেয়ী')),
                  DropdownMenuItem(value: 'মালেকী', child: Text('মালেকী')),
                  DropdownMenuItem(value: 'হাম্বলী', child: Text('হাম্বলী')),
                ],
                onChanged: (v) {
                  if (v != null) setDlg(() => school = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
            ElevatedButton(
              onPressed: () {
                if (cityCtrl.text.trim().isNotEmpty) {
                  store.updateLocation(cityCtrl.text.trim(), school);
                }
                Navigator.pop(ctx);
              },
              child: const Text('সংরক্ষণ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('আরও ও সেটিংস', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.location_on_outlined, color: AppTheme.mint),
                title: const Text('অবস্থান ও মাজহাব'),
                subtitle: Text('${store.cityName} • ${store.madhhab}'),
                trailing: const Icon(Icons.edit, size: 20),
                onTap: () => _editLocation(context, store),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.alarm, color: AppTheme.mint),
                title: const Text('দৈনিক রিমাইন্ডার'),
                value: store.dailyReminder,
                onChanged: (_) => store.toggleSetting('daily'),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active_outlined, color: AppTheme.mint),
                title: const Text('দুরুদ রিমাইন্ডার'),
                value: store.duroodReminder,
                onChanged: (_) => store.toggleSetting('durood'),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.history, color: AppTheme.mint),
                title: const Text('ইস্তিগফার রিমাইন্ডার'),
                value: store.istighfarReminder,
                onChanged: (_) => store.toggleSetting('istighfar'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('সংরক্ষিত তথ্য', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 8),
              Text('বুকমার্ক করা সূরা: ${bnInt(store.bookmarkedSurahs.length)}টি', style: const TextStyle(color: AppTheme.muted)),
              Text('বুকমার্ক করা দোয়া: ${bnInt(store.bookmarkedDuas.length)}টি', style: const TextStyle(color: AppTheme.muted)),
              const SizedBox(height: 8),
              const Text('নূর ডেইলি • ভার্সন ১.০.০', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}
