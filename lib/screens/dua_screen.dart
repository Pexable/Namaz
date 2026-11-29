import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';

class DuaScreen extends StatefulWidget {
  const DuaScreen({super.key});

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> {
  String selectedCategory = 'সব';

  final List<String> categories = const [
    'সব',
    'সকাল-সন্ধ্যার যিকর',
    'দৈনন্দিন জীবন',
    'সালাত-নামাজ',
    'সাওম',
    'কুরআন থেকে',
  ];

  void _openDuaDetail(BuildContext context, AppStore store, DuaItem d) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(d.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                IconButton(
                  onPressed: () => store.toggleDuaBookmark(d.id),
                  icon: Icon(
                    store.bookmarkedDuas.contains(d.id) ? Icons.bookmark : Icons.bookmark_border,
                    color: AppTheme.mint,
                  ),
                ),
              ],
            ),
            Text('${d.category} • ${d.reference}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
            const Divider(height: 22),
            Text(d.arabic, textAlign: TextAlign.right, style: const TextStyle(fontSize: 21, color: AppTheme.mint, height: 1.7)),
            const SizedBox(height: 12),
            Text(d.banglaMeaning, style: const TextStyle(fontSize: 15, height: 1.5)),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final list = selectedCategory == 'সব'
        ? AppStore.duas
        : AppStore.duas.where((d) => d.category == selectedCategory).toList();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('দোয়া ও যিকর', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            IconButton(
              onPressed: () => showSearch(context: context, delegate: DuaSearchDelegate(store)),
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = categories[i];
              return ChoiceChip(
                label: Text(cat),
                selected: selectedCategory == cat,
                onSelected: (_) => setState(() => selectedCategory = cat),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        ...list.map((d) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                onTap: () => _openDuaDetail(context, store, d),
                leading: CircleAvatar(
                  backgroundColor: AppTheme.green.withOpacity(.22),
                  child: const Icon(Icons.volunteer_activism, color: AppTheme.mint),
                ),
                title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(d.banglaMeaning, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                trailing: const Icon(Icons.chevron_right),
              ),
            )),
      ],
    );
  }
}

class DuaSearchDelegate extends SearchDelegate<String> {
  final AppStore store;
  DuaSearchDelegate(this.store);

  @override
  String get searchFieldLabel => 'দোয়া খুঁজুন';

  @override
  List<Widget>? buildActions(BuildContext context) => [
        IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear)),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        onPressed: () => close(context, ''),
        icon: const Icon(Icons.arrow_back),
      );

  @override
  Widget buildResults(BuildContext context) => _buildMatches();

  @override
  Widget buildSuggestions(BuildContext context) => _buildMatches();

  Widget _buildMatches() {
    final q = query.trim().toLowerCase();
    final matches = q.isEmpty
        ? AppStore.duas
        : AppStore.duas.where((d) => d.title.toLowerCase().contains(q) || d.banglaMeaning.toLowerCase().contains(q) || d.category.toLowerCase().contains(q)).toList();

    if (matches.isEmpty) {
      return const Center(child: Text('কোনো দোয়া পাওয়া যায়নি'));
    }

    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (context, i) {
        final d = matches[i];
        return ListTile(
          title: Text(d.title),
          subtitle: Text(d.banglaMeaning, maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => close(context, d.title),
        );
      },
    );
  }
}
