import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'location_screen.dart';
import 'tasbih_screen.dart';

class FeaturesScreen extends StatelessWidget {
  const FeaturesScreen({super.key});

  void _openTasbihModal(BuildContext context, AppStore store) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final current = store.currentDhikr;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'ডিজিটাল তাসবিহ',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: store.selectedDhikrId,
                    decoration: const InputDecoration(
                      labelText: 'যিকর নির্বাচন করুন',
                      filled: true,
                    ),
                    items: AppStore.dhikrPresets
                        .map(
                          (d) => DropdownMenuItem<String>(
                            value: d.id,
                            child: Text(d.title),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val == null) return;
                      final chosen = AppStore.dhikrPresets.firstWhere(
                        (d) => d.id == val,
                        orElse: () => AppStore.dhikrPresets.first,
                      );
                      store.selectDhikr(chosen);
                      setModalState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    current.arabic,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, color: AppTheme.mint),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${bnInt(store.tasbihCount)} / ${bnInt(store.tasbihTarget)}',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [33, 99, 100].map((target) {
                      return ChoiceChip(
                        label: Text(bnInt(target)),
                        selected: store.tasbihTarget == target,
                        onSelected: (_) {
                          store.setTasbihTarget(target);
                          setModalState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            store.incrementTasbih();
                            setModalState(() {});
                          },
                          icon: const Icon(Icons.touch_app),
                          label: const Text('কাউন্ট +১'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () {
                          store.resetTasbih();
                          setModalState(() {});
                        },
                        child: const Text('রিসেট'),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TasbihScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.open_in_full, color: AppTheme.mint),
                        tooltip: 'সম্পূর্ণ স্ক্রিন',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openZakatCalculator(BuildContext context) {
    final ctrl = TextEditingController();
    double zakat = 0;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'যাকাত ক্যালকুলেটর (২.৫%)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ctrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'মোট যাকাতযোগ্য সম্পদ (টাকা)',
                    filled: true,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final amount = double.tryParse(ctrl.text.trim()) ?? 0;
                    setModalState(() => zakat = amount * 0.025);
                  },
                  child: const Text('হিসাব করুন'),
                ),
                const SizedBox(height: 14),
                Text(
                  'প্রদেয় যাকাত: ৳${bn(zakat.toStringAsFixed(2))}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.mint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final pct = (store.amalProgress * 100).round();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'ফিচার্স',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
              const Text(
                'আজকের আমল ট্র্যাক করুন',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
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
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: store.waqtDone.entries
                    .map(
                      (e) => FilterChip(
                        label: Text(e.key),
                        selected: e.value,
                        onSelected: (_) => store.toggleWaqt(e.key),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            _tile(
              icon: Icons.touch_app,
              title: 'ডিজিটাল তাসবিহ',
              subtitle: '${bnInt(store.tasbihCount)} কাউন্ট',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TasbihScreen()),
              ),
              onLongPress: () => _openTasbihModal(context, store),
            ),
            _tile(
              icon: Icons.calculate,
              title: 'যাকাত ক্যালকুলেটর',
              subtitle: '২.৫% হিসাব',
              onTap: () => _openZakatCalculator(context),
            ),
            _tile(
              icon: Icons.location_on_outlined,
              title: 'অবস্থান ও মাজহাব',
              subtitle: '${store.cityName} • ${store.madhhab}',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LocationScreen()),
              ),
            ),
            _tile(
              icon: Icons.notifications_active,
              title: 'দুরুদ রিমাইন্ডার',
              subtitle: store.duroodReminder ? 'চালু আছে' : 'বন্ধ আছে',
              onTap: () {
                store.toggleSetting('durood');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      store.duroodReminder
                          ? 'দুরুদ রিমাইন্ডার চালু করা হয়েছে'
                          : 'দুরুদ রিমাইন্ডার বন্ধ করা হয়েছে',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppTheme.mint, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
