import 'package:flutter/material.dart';
import 'data/app_store.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.loadFromDisk();
  runApp(SalahTimeApp(store: store));
  if (store.autoLocation) {
    store.detectLocation();
  }
}

class SalahTimeApp extends StatelessWidget {
  final AppStore store;
  const SalahTimeApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AppStoreProvider(
      store: store,
      child: MaterialApp(
        title: 'SalahTime',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MainShell(),
      ),
    );
  }
}
