import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../data/islamic.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'widgets_common.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selected = DateTime.now();

  void _moveMonth(int step) {
    setState(() => _selected = DateTime(_selected.year, _selected.month + step, 1));
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final now = DateTime.now();
    final first = DateTime(_selected.year, _selected.month, 1);
    final days = DateTime(_selected.year, _selected.month + 1, 0).day;
    final blanks = first.weekday % 7; // রবিবার থেকে শুরু

    return Scaffold(
      appBar: AppBar(title: const Text('ক্যালেন্ডার')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              title: weekdayNames[_selected.weekday - 1],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gregorianText(_selected)),
                  Text(banglaText(_selected)),
                  Text(hijriText(_selected, store.hijriOffset)),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(onPressed: () => _moveMonth(-1), icon: const Icon(Icons.chevron_left)),
                Expanded(
                  child: Text(
                    '${gregorianMonths[_selected.month - 1]} ${bnInt(_selected.year)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(onPressed: () => _moveMonth(1), icon: const Icon(Icons.chevron_right)),
              ],
            ),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.8,
              children: [
                for (final d in ['রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহ', 'শুক্র', 'শনি'])
                  Center(child: Text(d, style: const TextStyle(color: AppTheme.mint, fontSize: 12))),
                for (var i = 0; i < blanks; i++) const SizedBox(),
                for (var day = 1; day <= days; day++)
                  _dayCell(DateTime(_selected.year, _selected.month, day), now, store.hijriOffset),
              ],
            ),
            const SizedBox(height: 12),
            AppCard(
              title: 'হিজরি তারিখ সমন্বয় (চাঁদ দেখা অনুযায়ী)',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => store.setHijriOffset(store.hijriOffset - 1),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${bnInt(store.hijriOffset)} দিন'),
                  IconButton(
                    onPressed: () => store.setHijriOffset(store.hijriOffset + 1),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dayCell(DateTime date, DateTime now, int offset) {
    final selected = date.day == _selected.day;
    final today = AppStore.dayKey(date) == AppStore.dayKey(now);
    return InkWell(
      onTap: () => setState(() => _selected = date),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: selected ? AppTheme.green : AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: today ? Border.all(color: AppTheme.mint) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(bnInt(date.day), style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(bnInt(hijriDate(date, offset).day),
                style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
