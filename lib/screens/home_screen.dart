import 'dart:async';
import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../data/islamic.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'alarm_screen.dart';
import 'ayat_screen.dart';
import 'calendar_screen.dart';
import 'location_screen.dart';
import 'qibla_screen.dart';
import 'tasbih_screen.dart';
import 'tracker_screen.dart';
import 'widgets_common.dart';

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
      if (!mounted) return;
      AppStoreProvider.of(context).ensureToday();
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _shortcut(Widget icon, String label, VoidCallback onTap) => Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Column(
            children: [
              CircleAvatar(radius: 27, backgroundColor: AppTheme.card, child: icon),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final info = store.computePrayers(_now);
    // সূর্যোদয় থেকে যোহর পর্যন্ত কোনো ফরজ ওয়াক্ত চলমান নয়
    final morningGap =
        !_now.isBefore(info.sunrise) && _now.isBefore(info.prayers[1].start);
    final special = _now.weekday == DateTime.friday
        ? 'আজ শুক্রবার, সূরা আল-কাহফ পড়ার ও বেশি দরুদ পাঠের দিন'
        : _now.weekday == DateTime.monday || _now.weekday == DateTime.thursday
            ? 'আজ ${weekdayNames[_now.weekday - 1]}, বান্দার আমল পেশ করার দিন'
            : 'আজ ${weekdayNames[_now.weekday - 1]}, অল্প হলেও নিয়মিত আমল করুন';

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
        ForbiddenWarning(now: _now),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Text(morningGap ? 'যোহর' : info.currentPrayer.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.mint)),
              const SizedBox(height: 4),
              Text(morningGap ? 'শুরু হতে বাকি' : 'শেষ হতে বাকি', style: const TextStyle(color: AppTheme.muted, fontSize: 13)),
              const SizedBox(height: 6),
              Text(countdown(info.remainingInCurrent), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                'পরবর্তী ওয়াক্ত: ${info.nextPrayer.name} (${clock(info.nextPrayer.start)} শুরু)',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const Divider(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('সূর্যোদয়: ${clock(info.sunrise)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                  Text('সূর্যাস্ত: ${clock(info.sunset)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              Text(gregorianText(_now)),
              Text(banglaText(_now)),
              Text(hijriText(_now, store.hijriOffset), style: const TextStyle(color: AppTheme.mint)),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => _open(const AlarmScreen()),
                      icon: const Icon(Icons.notifications),
                      label: const Text('অ্যালার্ম'),
                    ),
                  ),
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => _open(const CalendarScreen()),
                      icon: const Icon(Icons.calendar_month),
                      label: const Text('ক্যালেন্ডার'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        AppCard(
          child: Text(special, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        ),
        AmalCard(onStartQuran: () => widget.onNavigateTab(1)),
        AppCard(
          title: 'শীর্ষ ফিচার',
          child: Row(
            children: [
              _shortcut(
                Text('${bnInt(store.trackerPercent)}%', style: const TextStyle(color: Colors.white)),
                'ট্র্যাকার',
                () => _open(const TrackerScreen()),
              ),
              _shortcut(const Icon(Icons.menu_book, color: AppTheme.mint), 'কুরআন', () => widget.onNavigateTab(1)),
              _shortcut(const Icon(Icons.explore, color: AppTheme.mint), 'ক্বিবলা', () => _open(const QiblaScreen())),
              _shortcut(
                const Icon(Icons.healing, color: AppTheme.mint),
                'রুকইয়াহ',
                () => _open(const AyatListScreen(title: 'রুকইয়াহ', items: ruqyahAyat)),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: info.prayers.map((slot) {
              final isCurrent =
                  !morningGap && slot.name == info.currentPrayer.name;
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
                  subtitle: Text('${clock(slot.start)} - ${clock(slot.end)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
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
        ForbiddenTimesCard(now: _now),
        NaflTimesCard(now: _now),
        SehriIftarCard(now: _now),
        TextButton(
          onPressed: () => _open(const SehriLargeScreen()),
          child: const Text('বড় করে দেখুন'),
        ),
        const Text('আজকের কুরআনের দোয়া', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        AyatView(ayat: duaOfDay(_now)),
        TextButton(
          onPressed: () => _open(const AyatListScreen(title: 'কুরআনের দোয়া', items: quranDuas)),
          child: const Text('আরও দেখুন'),
        ),
        OutlinedButton.icon(
          onPressed: () => _open(const TasbihScreen()),
          icon: const Icon(Icons.touch_app),
          label: Text('তাসবিহ (${bnInt(store.tasbihCount)})'),
        ),
        const SizedBox(height: 14),
        const ShareCard(),
      ],
    );
  }
}

class SehriLargeScreen extends StatefulWidget {
  const SehriLargeScreen({super.key});

  @override
  State<SehriLargeScreen> createState() => _SehriLargeScreenState();
}

class _SehriLargeScreenState extends State<SehriLargeScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('সাহরি ও ইফতার')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [SehriIftarCard(now: DateTime.now(), large: true)],
        ),
      ),
    );
  }
}
