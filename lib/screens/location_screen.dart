import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  late String _selectedCityName;
  late double _lat;
  late double _lng;
  late String _madhhab;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = AppStoreProvider.of(context);
    _selectedCityName = store.cityName;
    _lat = store.latitude;
    _lng = store.longitude;
    _madhhab = store.madhhab;
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('অবস্থান')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text('অবস্থান নির্ধারণ করুন', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text(
              'আমরা নামাজ এবং রোজার সঠিক সময় গণনার জন্য আপনার শহর ব্যবহার করব',
              style: TextStyle(color: AppTheme.muted, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.mint.withOpacity(.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('বর্তমান নির্বাচিত অবস্থান', style: TextStyle(color: AppTheme.mint, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(_selectedCityName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('অক্ষাংশ: ${_lat.toStringAsFixed(4)}, দ্রাঘিমাংশ: ${_lng.toStringAsFixed(4)}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('শহর বেছে নিন', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            ...AppStore.cities.map((c) {
              final active = c.name == _selectedCityName;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: active ? AppTheme.green.withOpacity(.35) : AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: Icon(Icons.location_on, color: active ? AppTheme.mint : AppTheme.muted),
                  title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: active ? const Icon(Icons.check_circle, color: AppTheme.mint) : null,
                  onTap: () => setState(() {
                    _selectedCityName = c.name;
                    _lat = c.lat;
                    _lng = c.lng;
                  }),
                ),
              );
            }),
            const SizedBox(height: 12),
            const Text('মাজহাব', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Row(
              children: ['হানাফী', 'শাফেয়ী'].map((m) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: m == 'হানাফী' ? 8 : 0),
                    child: ChoiceChip(
                      label: SizedBox(width: double.infinity, child: Text(m, textAlign: TextAlign.center)),
                      selected: _madhhab == m,
                      onSelected: (_) => setState(() => _madhhab = m),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.green, foregroundColor: Colors.white),
                onPressed: () {
                  store.setLocation(name: _selectedCityName, lat: _lat, lng: _lng, school: _madhhab);
                  Navigator.pop(context);
                },
                child: const Text('সংরক্ষণ করুন', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
