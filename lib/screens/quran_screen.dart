import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';
import 'surah_reader_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  bool surahTab = true;
  bool onlyBookmarks = false;
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final q = _search.text.trim().toLowerCase();

    final filtered = AppStore.surahs.where((s) {
      final matchesText = q.isEmpty ||
          s.banglaName.toLowerCase().contains(q) ||
          s.meaning.toLowerCase().contains(q) ||
          s.arabic.contains(q) ||
          bnInt(s.number).contains(q) ||
          s.number.toString().contains(q);
      final matchesBookmark =
          !onlyBookmarks || store.bookmarkedSurahs.contains(s.number);
      return matchesText && matchesBookmark;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'আল-কুরআন',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            FilterChip(
              label: const Text('বুকমার্ক'),
              selected: onlyBookmarks,
              onSelected: (v) => setState(() => onlyBookmarks = v),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.green,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'সর্বশেষ পঠিত',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                store.lastReadTitle,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                store.lastReadSubtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'সূরা বা অর্থ খুঁজুন…',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.clear),
                  ),
            filled: true,
          ),
        ),
        const SizedBox(height: 14),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('সূরাসমূহ')),
            ButtonSegment(value: false, label: Text('পারা')),
          ],
          selected: {surahTab},
          onSelectionChanged: (s) => setState(() => surahTab = s.first),
        ),
        const SizedBox(height: 10),
        if (surahTab) ...[
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'কোনো সূরা পাওয়া যায়নি',
                  style: TextStyle(color: AppTheme.muted),
                ),
              ),
            )
          else
            ...filtered.map((s) {
              final isBookmarked = store.bookmarkedSurahs.contains(s.number);
              final firstVerseBn =
                  s.sampleVerses.isNotEmpty ? s.sampleVerses.first.bn : '';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  onTap: () {
                    store.setLastRead('${s.banglaName} • আয়াত ১', firstVerseBn);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SurahReaderScreen(surah: s),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.green.withOpacity(.25),
                    child: Text(
                      bnInt(s.number),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.mint,
                      ),
                    ),
                  ),
                  title: Text(
                    s.banglaName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${s.meaning} • ${s.revelation} • ${bnInt(s.verses)} আয়াত',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.arabic,
                        style: const TextStyle(fontSize: 18, color: AppTheme.mint),
                      ),
                      IconButton(
                        onPressed: () => store.toggleSurahBookmark(s.number),
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          size: 20,
                          color: isBookmarked ? AppTheme.mint : AppTheme.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ] else ...[
          ...List.generate(30, (i) {
            final paraNo = i + 1;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.green.withOpacity(.25),
                  child: Text(
                    bnInt(paraNo),
                    style: const TextStyle(color: AppTheme.mint),
                  ),
                ),
                title: Text(
                  'পারা ${bnInt(paraNo)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'পারা খুলুন',
                  style: TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ParaReaderScreen(paraNumber: paraNo),
                  ),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class ParaReaderScreen extends StatelessWidget {
  final int paraNumber;
  const ParaReaderScreen({super.key, required this.paraNumber});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final startIdx = ((paraNumber - 1) * 4) % AppStore.surahs.length;
    final paraSurahs = List.generate(4, (i) {
      return AppStore.surahs[(startIdx + i) % AppStore.surahs.length];
    });

    return Scaffold(
      appBar: AppBar(title: Text('পারা ${bnInt(paraNumber)}')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.green,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'পারা ${bnInt(paraNumber)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'যেকোনো সূরায় ট্যাপ করে আয়াত ও অর্থ পড়ুন।',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...paraSurahs.map((s) {
              final firstBn =
                  s.sampleVerses.isNotEmpty ? s.sampleVerses.first.bn : '';
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  onTap: () {
                    store.setLastRead(
                      'পারা ${bnInt(paraNumber)} • ${s.banglaName}',
                      firstBn,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SurahReaderScreen(surah: s),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.green.withOpacity(.25),
                    child: Text(
                      bnInt(s.number),
                      style: const TextStyle(
                        color: AppTheme.mint,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    s.banglaName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${s.meaning} • ${bnInt(s.verses)} আয়াত',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
