import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'features_screen.dart';
import 'quran_screen.dart';
import 'dua_screen.dart';
import 'more_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [HomeScreen(), FeaturesScreen(), QuranScreen(), DuaScreen(), MoreScreen()];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: index, children: pages)),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (v) => setState(() => index = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'হোম'),
        NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'ফিচার্স'),
        NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'কুরআন'),
        NavigationDestination(icon: Icon(Icons.volunteer_activism_outlined), label: 'দোয়া'),
        NavigationDestination(icon: Icon(Icons.more_horiz), label: 'অন্যান্য'),
      ],
    ),
  );
}
