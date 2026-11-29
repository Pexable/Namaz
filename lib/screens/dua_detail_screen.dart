// lib/screens/dua_detail_screen.dart
import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';

class DuaDetailScreen extends StatelessWidget {
  final DuaItem dua;
  const DuaDetailScreen({super.key, required this.dua});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final bookmarked = store.bookmarkedDuas.contains(dua.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(dua.title),
        actions: [
          IconButton(
            onPressed: () => store.toggleDuaBookmark(dua.id),
            icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border, color: AppTheme.mint),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('${dua.category} • ${dua.reference}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                  const SizedBox(height: 16),
                  Text(dua.arabic, textAlign: TextAlign.right, style: const TextStyle(fontSize: 24, color: AppTheme.mint, height: 1.8)),
                  const SizedBox(height: 16),
                  Text(dua.banglaMeaning, style: const TextStyle(fontSize: 16, height: 1.6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
