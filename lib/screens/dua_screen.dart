import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import 'dua_detail_screen.dart';

class DuaScreen extends StatefulWidget {
  const DuaScreen({super.key});

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> {
  String selectedCategory = 'সব';
  bool showSearch = false;
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final categories = [
      'সব',
      'সকাল-সন্ধ্যার যিকর',
      'দৈনন্দিন জীবন',
      'সালাত-নামাজ',
      'সাওম',
      'কুরআন থেকে',
    ];

    final q = _search.text.trim().toLowerCase();
    final filtered = AppStore.duas.where((d) {
      final catOk = selectedCategory == 'সব' || d.category == selectedCategory;
      final qOk = q.isEmpty ||
          d.title.toLowerCase().contains(q) ||
          d.banglaMeaning.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'দোয়া ও যিকর',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: () => setState(() {
                  showSearch = !showSearch;
                  if (!showSearch) _search.clear();
                }),
                icon: Icon(showSearch ? Icons.close : Icons.search),
              ),
            ],
          ),
          if (showSearch) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'দোয়া বা যিকর খুঁজুন…',
                prefixIcon: Icon(Icons.search),
                filled: true,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                final active = selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: active,
                    onSelected: (_) => setState(() => selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'কোনো দোয়া বা যিকর পাওয়া যায়নি',
                  style: TextStyle(color: AppTheme.muted),
                ),
              ),
            )
          else
            ...filtered.map((dua) {
              final isSaved = store.bookmarkedDuas.contains(dua.id);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DuaDetailScreen(dua: dua),
                    ),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.green.withOpacity(.25),
                    child: const Icon(
                      Icons.volunteer_activism,
                      color: AppTheme.mint,
                    ),
                  ),
                  title: Text(
                    dua.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      dua.banglaMeaning,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => store.toggleDuaBookmark(dua.id),
                        icon: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: isSaved ? AppTheme.mint : AppTheme.muted,
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
