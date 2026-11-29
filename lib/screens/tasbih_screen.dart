import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class TasbihScreen extends StatelessWidget {
  const TasbihScreen({super.key});

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final preset = store.currentDhikr;
    final progress = (store.tasbihCount / store.tasbihTarget).clamp(0.0, 1.0);
    final rounds = store.tasbihCount ~/ store.tasbihTarget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('তাসবিহ'),
        actions: [
          IconButton(
            onPressed: store.resetTasbih,
            icon: const Icon(Icons.refresh),
            tooltip: 'রিসেট',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Text(preset.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.mint)),
                  const SizedBox(height: 8),
                  Text(preset.arabic, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, height: 1.6)),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 10,
                            backgroundColor: Colors.white12,
                            color: AppTheme.mint,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(bn(_two(store.tasbihCount)), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                            Text('লক্ষ্য: ${bnInt(store.tasbihTarget)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('সম্পন্ন রাউন্ড: ${bnInt(rounds)}', style: const TextStyle(color: AppTheme.muted)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [33, 99, 100].map((t) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(bnInt(t)),
                          selected: store.tasbihTarget == t,
                          onSelected: (_) => store.setTasbihTarget(t),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.green, foregroundColor: Colors.white),
                      onPressed: store.incrementTasbih,
                      icon: const Icon(Icons.touch_app),
                      label: const Text('গণনা করুন', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('তাসবিহ নির্বাচন করুন', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...AppStore.dhikrPresets.map((item) {
              final selected = item.id == store.selectedDhikrId;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.green.withOpacity(.35) : AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: selected ? Border.all(color: AppTheme.mint) : null,
                ),
                child: ListTile(
                  onTap: () => store.selectDhikr(item),
                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${item.arabic} • লক্ষ্য ${bnInt(item.target)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                  trailing: Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked, color: selected ? AppTheme.mint : AppTheme.muted),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
