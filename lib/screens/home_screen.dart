import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int tabIndex) onNavigateTab;
  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final pct = (store.amalProgress * 100).round();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('নূর ডেইলি', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('${store.cityName} • ${store.madhhab}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              onPressed: () => onNavigateTab(4),
              icon: const Icon(Icons.settings_outlined, color: AppTheme.mint),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.green,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('আজকের আমল ট্র্যাক করুন', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: store.amalProgress,
                minHeight: 9,
                backgroundColor: Colors.white24,
                color: AppTheme.mint,
              ),
              const SizedBox(height: 8),
              Text(
                '${bnInt(store.completedWaqtCount)} / ৫ ওয়াক্ত • ${bnInt(pct)}% সম্পন্ন',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: store.waqtDone.entries.map((entry) {
                  return FilterChip(
                    label: Text(entry.key),
                    selected: entry.value,
                    onSelected: (_) => store.toggleWaqt(entry.key),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.selectedDhikr, style: const TextStyle(color: AppTheme.mint, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      '${bnInt(store.tasbihCount)} / ${bnInt(store.tasbihTarget)}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: store.incrementTasbih,
                icon: const Icon(Icons.add),
                label: const Text('তাসবিহ'),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: store.resetTasbih,
                icon: const Icon(Icons.refresh),
                tooltip: 'রিসেট',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _quickCard(
                context,
                icon: Icons.menu_book,
                title: 'আল-কুরআন',
                subtitle: store.lastReadTitle,
                onTap: () => onNavigateTab(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _quickCard(
                context,
                icon: Icons.volunteer_activism,
                title: 'দোয়া ও যিকর',
                subtitle: '${bnInt(AppStore.duas.length)}টি দোয়া',
                onTap: () => onNavigateTab(2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _quickCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.mint),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
