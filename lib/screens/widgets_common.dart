import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../data/islamic.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

/// সব স্ক্রিনে ব্যবহৃত কার্ড।
class AppCard extends StatelessWidget {
  final String? title;
  final Widget child;
  const AppCard({super.key, this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(title!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

Widget _timeRow(IconData icon, String name, String time) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.mint, size: 20),
          const SizedBox(width: 10),
          Text(name),
          const SizedBox(width: 8),
          Expanded(child: Text(time, textAlign: TextAlign.right)),
        ],
      ),
    );

typedef ForbiddenWindow = ({String name, DateTime start, DateTime end});

/// আজকের তিনটি নিষিদ্ধ সময়।
List<ForbiddenWindow> forbiddenWindows(AppStore store, DateTime now) {
  final info = store.computePrayers(now);
  final dhuhr = info.prayers[1].start;
  return [
    (
      name: 'সূর্যোদয়',
      start: info.sunrise,
      end: info.sunrise.add(const Duration(minutes: 15)),
    ),
    (
      name: 'মধ্যাহ্ন',
      start: dhuhr.subtract(const Duration(minutes: 8)),
      end: dhuhr,
    ),
    (
      name: 'সূর্যাস্ত',
      start: info.sunset.subtract(const Duration(minutes: 15)),
      end: info.sunset,
    ),
  ];
}

/// নিষিদ্ধ সময় চলাকালে বা শুরুর ১০ মিনিট আগে সতর্কতা দেখায়।
class ForbiddenWarning extends StatelessWidget {
  final DateTime now;
  const ForbiddenWarning({super.key, required this.now});

  @override
  Widget build(BuildContext context) {
    for (final w in forbiddenWindows(AppStoreProvider.of(context), now)) {
      final active = !now.isBefore(w.start) && now.isBefore(w.end);
      final soon = now.isBefore(w.start) &&
          w.start.difference(now) <= const Duration(minutes: 10);
      if (!active && !soon) continue;

      var message = active
          ? 'এখন সালাত আদায় থেকে বিরত থাকুন।'
          : 'একটু পরেই নিষিদ্ধ সময় শুরু হবে।';
      if (active && w.name == 'সূর্যাস্ত') {
        message = 'আজকের আসর বাকি থাকলে আদায় করে নিন, অন্য সালাত থেকে বিরত থাকুন।';
      }

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF8E3B3B) : const Color(0xFF7A5A1E),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    active
                        ? 'সতর্কতা: নিষিদ্ধ সময় চলছে (${w.name})'
                        : 'সতর্কতা: নিষিদ্ধ সময় আসছে (${w.name})',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(message, style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(
                    active
                        ? 'শেষ হতে বাকি ${countdown(w.end.difference(now))}'
                        : 'শুরু হতে বাকি ${countdown(w.start.difference(now))}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class ForbiddenTimesCard extends StatelessWidget {
  final DateTime now;
  const ForbiddenTimesCard({super.key, required this.now});

  Widget _box(String name, DateTime start, DateTime end) {
    final active = !now.isBefore(start) && now.isBefore(end);
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF8E3B3B) : const Color(0xFF4A2A2C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(name, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            FittedBox(child: Text('${clock(start)} - ${clock(end)}')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final windows = forbiddenWindows(AppStoreProvider.of(context), now);
    return AppCard(
      title: 'সালাতের নিষিদ্ধ সময়',
      child: Row(
        children: [
          for (final w in windows) _box(w.name, w.start, w.end),
        ],
      ),
    );
  }
}

class NaflTimesCard extends StatelessWidget {
  final DateTime now;
  const NaflTimesCard({super.key, required this.now});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final today = store.computePrayers(now);
    // ফজরের আগে হলে চলমান রাত গতকাল সন্ধ্যায় শুরু হয়েছে
    final beforeFajr = now.isBefore(today.prayers[0].start);
    final evening = beforeFajr
        ? store.computePrayers(DateTime(now.year, now.month, now.day - 1, 12))
        : today;
    final morning = beforeFajr
        ? today
        : store.computePrayers(DateTime(now.year, now.month, now.day + 1, 12));
    final maghrib = evening.prayers[3].start;
    final nextFajr = morning.prayers[0].start;
    final night = nextFajr.difference(maghrib);
    final lastThird = maghrib.add(Duration(minutes: night.inMinutes * 2 ~/ 3));
    final dhuhr = today.prayers[1].start;

    return AppCard(
      title: 'নফল সালাতের সময়',
      child: Column(
        children: [
          _timeRow(Icons.wb_sunny, 'দুহা',
              '${clock(today.sunrise.add(const Duration(minutes: 16)))} - ${clock(dhuhr.subtract(const Duration(minutes: 9)))}'),
          _timeRow(Icons.mosque, 'জাওয়াল শেষ', clock(dhuhr)),
          _timeRow(Icons.wb_cloudy, 'আওয়াবিন',
              'মাগরিবের পর - ${clock(today.prayers[4].start)}'),
          _timeRow(Icons.bedtime, 'তাহাজ্জুদ', 'ইশার পর - ${clock(nextFajr)}'),
          Text(
            'রাতের শেষ ১/৩ শুরু: ${clock(lastThird)}',
            textAlign: TextAlign.right,
            style: const TextStyle(color: AppTheme.mint, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class SehriIftarCard extends StatelessWidget {
  final DateTime now;
  final bool large;
  const SehriIftarCard({super.key, required this.now, this.large = false});

  Widget _cell(String value, String label) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Column(
          children: [
            FittedBox(
              child: Text(value,
                  style: TextStyle(fontSize: large ? 48 : 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final today = store.computePrayers(now);
    final tomorrow =
        store.computePrayers(DateTime(now.year, now.month, now.day + 1, 12));
    final sehri = now.isBefore(today.prayers[0].start)
        ? today.prayers[0].start
        : tomorrow.prayers[0].start;
    final iftar = now.isBefore(today.sunset) ? today.sunset : tomorrow.sunset;
    final sehriFirst = sehri.isBefore(iftar);
    final target = sehriFirst ? sehri : iftar;
    final cells = [
      _cell(clock(sehri), 'পরবর্তী সাহরি শেষ'),
      _cell(clock(iftar), 'পরবর্তী ইফতার'),
      _cell(countdown(target.difference(now)),
          sehriFirst ? 'সাহরির বাকি' : 'ইফতারের বাকি'),
    ];
    return AppCard(
      title: 'সাহরি ও ইফতার',
      child: large
          ? Column(children: cells)
          : Row(children: cells.map((c) => Expanded(child: c)).toList()),
    );
  }
}

class AmalCard extends StatelessWidget {
  final VoidCallback onStartQuran;
  const AmalCard({super.key, required this.onStartQuran});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final done = store.completedAmalCount;
    return AppCard(
      title: 'আজকের আমল • ${bnInt(done)}/${bnInt(AppStore.amalItems.length)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('হোক অল্প আমল, কিন্তু নিয়মিত',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('গণনা বাড়াতে চাপ দিন, শূন্য করতে ধরে রাখুন',
              style: TextStyle(color: AppTheme.muted, fontSize: 12)),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: AppStore.amalItems.map((item) {
              final count = store.amalCount(item);
              final complete = store.amalDone(item);
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => store.addAmal(item),
                  onLongPress: () => store.resetAmal(item),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 48,
                        height: 48,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox.expand(
                              child: CircularProgressIndicator(
                                value: count / item.target,
                                strokeWidth: 4,
                                backgroundColor: Colors.white12,
                                color: AppTheme.mint,
                              ),
                            ),
                            Icon(complete ? Icons.check : item.icon,
                                color: AppTheme.mint, size: 22),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(child: Text(item.title, style: const TextStyle(fontSize: 12))),
                      Text(
                        complete ? 'শেষ' : '${bnInt(count)}/${bnInt(item.target)}',
                        style: const TextStyle(color: AppTheme.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.green,
              foregroundColor: Colors.white,
            ),
            onPressed: onStartQuran,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('কুরআন পড়তে যাই'),
          ),
        ],
      ),
    );
  }
}

class ShareCard extends StatelessWidget {
  const ShareCard({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    return AppCard(
      title: 'অ্যাপটি ছড়িয়ে দিন',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(bnInt(store.shareCount),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 36, color: AppTheme.mint, fontWeight: FontWeight.bold)),
          const Text('বার শেয়ার বাটন ব্যবহার করেছেন', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              final ok = await shareText(
                'SalahTime: নামাজের সময়, কুরআন, দোয়া ও আমল ট্র্যাকার\n$appShareLink',
              );
              if (ok) {
                store.addShare();
              } else if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('শেয়ার খোলা যায়নি')),
                );
              }
            },
            icon: const Icon(Icons.share),
            label: const Text('শেয়ার'),
          ),
        ],
      ),
    );
  }
}
