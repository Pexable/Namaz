import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  bool surahTab = true;
  final search = TextEditingController();
  final surahs = <List<String>>[
    ['الفاتحة', 'আল-ফাতিহা', 'সূচনা', '৭', 'মাক্কী'],
    ['البقرة', 'আল-বাকারা', 'গাভী', '২৮৬', 'মাদানী'],
    ['آل عمران', 'আলে ইমরান', 'ইমরানের পরিবার', '২০০', 'মাদানী'],
    ['النساء', 'আন-নিসা', 'নারী', '১৭৬', 'মাদানী'],
    ['المائدة', 'আল-মায়িদাহ', 'খাদ্য পরিবেশিত টেবিল', '১২০', 'মাদানী'],
    ['الأنعام', 'আল-আনআম', 'গবাদি পশু', '১৬৫', 'মাক্কী'],
    ['الأعراف', 'আল-আরাফ', 'উঁচু স্থান', '২০৬', 'মাক্কী'],
    ['الأنفال', 'আল-আনফাল', 'যুদ্ধলব্ধ সম্পদ', '৭৫', 'মাদানী'],
    ['التوبة', 'আত-তাওবাহ', 'অনুশোচনা', '১২৯', 'মাদানী'],
    ['يونس', 'ইউনুস', 'নবী ইউনুস', '১০৯', 'মাক্কী'],
    ['هود', 'হুদ', 'নবী হুদ', '১২৩', 'মাক্কী'],
    ['يوسف', 'ইউসুফ', 'নবী ইউসুফ', '১১১', 'মাক্কী'],
    ['الرعد', 'আর-রাদ', 'বজ্রধ্বনি', '৪৩', 'মাদানী'],
    ['إبراهيم', 'ইবরাহীম', 'নবী ইবরাহীম', '৫২', 'মাক্কী'],
    ['الحجر', 'আল-হিজর', 'পাথুরে ভূমি', '৯৯', 'মাক্কী'],
    ['النحل', 'আন-নাহল', 'মৌমাছি', '১২৮', 'মাক্কী'],
    ['الإسراء', 'আল-ইসরা', 'রাত্রি ভ্রমণ', '১১১', 'মাক্কী'],
    ['الكهف', 'আল-কাহফ', 'গুহা', '১১০', 'মাক্কী'],
    ['مريم', 'মারইয়াম', 'মারইয়াম', '৯৮', 'মাক্কী'],
    ['طه', 'ত্ব-হা', 'ত্ব-হা', '১৩৫', 'মাক্কী'],
  ];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = surahs
        .where((s) => s[1].contains(search.text) || s[2].contains(search.text))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'আল-কুরআন',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _action(Icons.play_circle, 'তিলাওয়াত'),
            _action(Icons.menu_book, 'তাফসীর'),
            _action(Icons.search, 'অনুসন্ধান'),
            _action(Icons.bookmark, 'বুকমার্ক'),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF205B43),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('সর্বশেষ পঠিত', style: TextStyle(color: Colors.white70)),
              SizedBox(height: 8),
              Text(
                'সূরা আল-ফাতিহা • আয়াত ১',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'আলহামদু লিল্লাহি রাব্বিল আলামীন',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('দ্রুত খুঁজুন', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ['আয়াতুল কুরসী', 'সূরা ইয়াসীন', 'সূরা আল-কাহফ']
              .map(
                (x) => ActionChip(
                  label: Text(x),
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$x নির্বাচন করা হয়েছে')),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'সূরা খুঁজুন…',
            prefixIcon: Icon(Icons.search),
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
        if (surahTab)
          ...filtered.map((s) {
            final i = surahs.indexOf(s) + 1;
            return Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.green.withOpacity(.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        bn('$i'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s[1],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${s[2]} • ${s[4]} • ${s[3]} আয়াত',
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    s[0],
                    style: const TextStyle(fontSize: 20, color: AppTheme.mint),
                  ),
                ],
              ),
            );
          })
        else
          ...List.generate(
            30,
            (i) => ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.surface,
                child: Text(bn('${i + 1}')),
              ),
              title: Text('পারা ${bn('${i + 1}')}'),
              subtitle: const Text('পারা ব্রাউজ করতে নির্বাচন করুন'),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('পারা টেক্সট ডেটা যুক্ত করতে হবে।')),
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'দ্রষ্টব্য: এই সংস্করণে নমুনা সূরা তালিকা আছে। পূর্ণ ১১৪ সূরার যাচাইকৃত আরবি পাঠ, অনুবাদ ও তাফসীর আলাদা কনটেন্ট ডেটাসেট হিসেবে যুক্ত করতে হবে।',
          style: TextStyle(color: AppTheme.muted, fontSize: 11),
        ),
      ],
    );
  }

  Widget _action(IconData icon, String label) => Expanded(
        child: InkWell(
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label ফিচারটি প্রস্তুত করা হচ্ছে।')),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.mint),
              const SizedBox(height: 5),
              Text(label, style: const TextStyle(fontSize: 10)),
            ],
          ),
        ),
      );
}
