import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DuaScreen extends StatelessWidget {
  const DuaScreen({super.key});

  final categories = const [
    ('সালাত-নামাজ', 'নামাজ সম্পর্কিত দোয়া', Icons.mosque),
    ('দৈনন্দিন জীবন', 'প্রতিদিনের প্রয়োজনীয় দোয়া', Icons.wb_sunny),
    ('সাওম', 'রোজা ও ইফতারের দোয়া', Icons.nights_stay),
    ('সকাল-সন্ধ্যার যিকর', 'সকাল ও সন্ধ্যার যিকর', Icons.wb_twilight),
    ('কুরআন থেকে', 'কুরআনে বর্ণিত দোয়া', Icons.menu_book),
    ('বিবিধ', 'অন্যান্য নির্বাচিত দোয়া', Icons.auto_awesome),
  ];

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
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
                onPressed: () => showSearch(context: context, delegate: DuaSearch()),
                icon: const Icon(Icons.search),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...categories.map(
            (c) => Container(
              margin: const EdgeInsets.only(bottom: 11),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: CircleAvatar(
                  backgroundColor: AppTheme.green.withOpacity(.22),
                  child: Icon(c.$3, color: AppTheme.mint),
                ),
                title: Text(
                  c.$1,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(c.$2),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${c.$1}: যাচাইকৃত দোয়ার তালিকা পরবর্তী কনটেন্ট প্যাকে যুক্ত হবে।',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}

class DuaSearch extends SearchDelegate<String> {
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
  Widget buildResults(BuildContext context) => const Center(
        child: Text('দোয়ার কনটেন্ট ডেটাসেট যুক্ত হলে অনুসন্ধান চালু হবে।'),
      );

  @override
  Widget buildSuggestions(BuildContext context) => const Center(
        child: Text('দোয়ার নাম বা বিষয় লিখুন'),
      );
}
