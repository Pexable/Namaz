import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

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

  void _openSurahReader(BuildContext context, AppStore store, SurahItem s) {
    store.setLastRead('সূরা ${s.banglaName} • আয়াত ১', s.sampleBangla);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${bnInt(s.number)}. ${s.banglaName} (${s.arabic})',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () => store.toggleSurahBookmark(s.number),
                  icon: Icon(
                    store.bookmarkedSurahs.contains(s.number)
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: AppTheme.mint,
                  ),
                ),
              ],
            ),
            Text('${s.meaning} • ${s.revelation} • ${bnInt(s.verses)} আয়াত', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
            const Divider(height: 24),
            Text(
              s.sampleArabic,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 22, color: AppTheme.mint, height: 1.7),
            ),
            const SizedBox(height: 12),
            Text(s.sampleBangla, style: const TextStyle(fontSize: 15, height: 1.5)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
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
      final matchesBookmark = !onlyBookmarks || store.bookmarkedSurahs.contains(s.number);
      return matchesText && matchesBookmark;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('আল-কুরআন', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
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
              const Text('সর্বশেষ পঠিত', style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 6),
              Text(store.lastReadTitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(store.lastReadSubtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70)),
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
              child: Center(child: Text('কোনো সূরা পাওয়া যায়নি', style: TextStyle(color: AppTheme.muted))),
            )
          else
            ...filtered.map((s) {
              final isBookmarked = store.bookmarkedSurahs.contains(s.number);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  onTap: () => _openSurahReader(context, store, s),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.green.withOpacity(.25),
                    child: Text(bnInt(s.number), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.mint)),
                  ),
                  title: Text(s.banglaName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${s.meaning} • ${s.revelation} • ${bnInt(s.verses)} আয়াত', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s.arabic, style: const TextStyle(fontSize: 18, color: AppTheme.mint)),
                      IconButton(
                        onPressed: () => store.toggleSurahBookmark(s.number),
                        icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border, size: 20, color: isBookmarked ? AppTheme.mint : AppTheme.muted),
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
                  child: Text(bnInt(paraNo), style: const TextStyle(color: AppTheme.mint)),
                ),
                title: Text('পারা ${bnInt(paraNo)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('পারা নির্বাচন করুন', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('পারা ${bnInt(paraNo)} নির্বাচিত হয়েছে')),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
