import 'dart:async';
import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'location_screen.dart';
import 'tasbih_screen.dart';

class HomeScreen extends StatefulWidget {
  final void Function(int tabIndex) onNavigateTab;
  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmtTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return bn('$h:$m');
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return bn('$h:$m:$s');
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final info = store.computePrayers(_now);
    final pct = (store.amalProgress * 100).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LocationScreen())),
                child: Row(
                  children: [
                    const Icon(Icons.location_on, color: AppTheme.mint, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${store.cityName} • ${store.madhhab}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LocationScreen())),
              icon: const Icon(Icons.edit_location_alt, size: 18, color: AppTheme.mint),
              label: const Text('পরিবর্তন', style: TextStyle(color: AppTheme.mint)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Text(info.currentPrayer.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.mint)),
              const SizedBox(height: 4),
              const Text('শেষ হতে বাকি', style: TextStyle(color: AppTheme.muted, fontSize: 13)),
              const SizedBox(height: 6),
              Text(_fmtDuration(info.remainingInCurrent), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                'পরবর্তী ওয়াক্ত: ${info.nextPrayer.name} (${_fmtTime(info.nextPrayer.start)} শুরু)',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('সূর্যোদয়: ${_fmtTime(info.sunrise)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                  Text('সূর্যাস্ত: ${_fmtTime(info.sunset)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: info.prayers.map((slot) {
              final isCurrent = slot.name == info.currentPrayer.name;
              final isNext = slot.name == info.nextPrayer.name;
              final done = store.waqtDone[slot.name] ?? false;

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isCurrent ? AppTheme.green.withOpacity(.4) : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: Icon(slot.icon, color: isCurrent ? AppTheme.mint : AppTheme.muted),
                  title: Text(
                    isNext ? '${slot.name} (পরবর্তী)' : slot.name,
                    style: TextStyle(fontWeight: isCurrent || isNext ? FontWeight.bold : FontWeight.w500),
                  ),
                  subtitle: Text('${_fmtTime(slot.start)} - ${_fmtTime(slot.end)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                  trailing: IconButton(
                    onPressed: () => store.toggleWaqt(slot.name),
                    icon: Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: done ? AppTheme.mint : AppTheme.muted,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.green,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('আজকের আমল • ${bnInt(store.completedWaqtCount)}/৫ (${bnInt(pct)}%)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: store.amalProgress,
                minHeight: 8,
                backgroundColor: Colors.white24,
                color: AppTheme.mint,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TasbihScreen())),
                      icon: const Icon(Icons.touch_app),
                      label: Text('তাসবিহ (${bnInt(store.tasbihCount)})'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
                      onPressed: () => widget.onNavigateTab(1),
                      icon: const Icon(Icons.menu_book),
                      label: const Text('কুরআন'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
