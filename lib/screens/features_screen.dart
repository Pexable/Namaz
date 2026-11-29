import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/section_title.dart';

class FeaturesScreen extends StatelessWidget {
  const FeaturesScreen({super.key});

  static const groups = {
    'প্রয়োজনীয় ইলম': [
      ('কুরআন', Icons.menu_book),
      ('আসমাউল হুসনা', Icons.auto_awesome),
      ('হাদিস', Icons.format_quote),
      ('দুআ', Icons.volunteer_activism),
      ('রুকইয়াহ', Icons.spa),
      ('নির্বাচিত প্রবন্ধ', Icons.article),
    ],
    'টুলস': [
      ('কিবলা কম্পাস', Icons.explore),
      ('ডিজিটাল তাসবিহ', Icons.touch_app),
      ('যাকাত ক্যালকুলেটর', Icons.calculate),
      ('কাছাকাছি মসজিদ', Icons.mosque),
    ],
    'রিমাইন্ডার': [
      ('দুরুদ রিমাইন্ডার', Icons.notifications),
      ('ইস্তিগফার', Icons.notifications_active),
      ('দৈনিক নোটিফিকেশন', Icons.alarm),
      ('মিসড নোটিফিকেশন', Icons.history),
    ],
    'ব্লগ পোস্ট': [
      ('কুরআনের শিক্ষা', Icons.lightbulb),
      ('রমযানের খাদ্যাভ্যাস', Icons.restaurant),
      ('আর্টিকেল', Icons.article_outlined),
      ('মাসনুন আমল', Icons.check_circle),
      ('মাসআলা', Icons.menu_book),
      ('প্রচলিত ভুল', Icons.info_outline),
    ],
  };

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'ফিচার্স',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
                Text(
                  'আজকের আমল ট্র্যাক করুন',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                LinearProgressIndicator(
                  value: .6,
                  minHeight: 9,
                  backgroundColor: Colors.white24,
                  color: AppTheme.mint,
                ),
                SizedBox(height: 8),
                Text('৩ / ৫ ওয়াক্ত • ৬০% সম্পন্ন'),
              ],
            ),
          ),
          ...groups.entries.map(
            (g) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(g.key),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: g.value.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: .98,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, i) {
                    final item = g.value[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${item.$1} ফিচারটি পরবর্তী সংস্করণে আসছে।'),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(item.$2, color: AppTheme.mint, size: 27),
                            const SizedBox(height: 9),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Text(
                                item.$1,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      );
}
