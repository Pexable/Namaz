// lib/app.dart
import 'package:flutter/material.dart';
import 'data/app_store.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

class NoorDailyApp extends StatefulWidget {
  const NoorDailyApp({super.key});

  @override
  State<NoorDailyApp> createState() => _NoorDailyAppState();
}

class _NoorDailyAppState extends State<NoorDailyApp> {
  final AppStore _store = AppStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStoreProvider(
      store: _store,
      child: MaterialApp(
        title: 'Noor Daily',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MainShell(),
      ),
    );
  }
}
