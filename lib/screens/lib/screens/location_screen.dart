import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  late String selectedSchool;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _labelCtrl;

  @override
  void initState() {
    super.initState();
    selectedSchool = 'হানাফী';
    _latCtrl = TextEditingController(text: '23.1634');
    _lngCtrl = TextEditingController(text: '89.2182');
    _labelCtrl = TextEditingController(text: 'পিনপয়েন্ট অবস্থান');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = AppStoreProvider.of(context);
    selectedSchool = store.madhhab;
    if (_latCtrl.text == '23.1634' && store.latitude != 23.1634) {
      _latCtrl.text = store.latitude.toStringAsFixed(4);
    }
    if (_lngCtrl.text == '89.2182' && store.longitude != 89.2182) {
      _lngCtrl.text = store.longitude.toStringAsFixed(4);
    }
  }

  @override
  void dispose() {
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  void _applyPinpoint(AppStore store) {
    final lat = double.tryParse(_latCtrl.text.trim());
    final lng = double.tryParse(_lngCtrl.text.trim());
    if (lat == null || lng == null || lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('সঠিক অক্ষাংশ ও দ্রাঘিমাংশ দিন')),
      );
      return;
    }
    final title = _labelCtrl.text.trim().isEmpty
        ? 'পিনপয়েন্ট (${lat.toStringAsFixed(2)}, ${lng.toStringAsFixed(2)})'
        : _labelCtrl.text.trim();

    store.setLocation(
      name: title,
      lat: lat,
      lng: lng,
      school: selectedSchool,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('পিনপয়েন্ট অবস্থান ও নামাজের সময় আপডেট হয়েছে')),
    );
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
            const Text(
              'অবস্থান নির্ধারণ করুন',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'নামাজ এবং রোজার সঠিক সময় গণনার জন্য শহর বা পিনপয়েন্ট স্থানাঙ্ক ব্যবহার করুন',
              style: TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.green.withOpacity(.35),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.mint.withOpacity(.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'বর্তমান নির্বাচিত অবস্থান',
                    style: TextStyle(color: AppTheme.mint, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    store.cityName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'অক্ষাংশ: ${bn(store.latitude.toStringAsFixed(4))}, দ্রাঘিমাংশ: ${bn(store.longitude.toStringAsFixed(4))} • ${store.madhhab}',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'মাজহাব নির্বাচন করুন',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'হানাফী', label: Text('হানাফী')),
                ButtonSegment(value: 'শাফিঈ', label: Text('শাফিঈ')),
              ],
              selected: {selectedSchool},
              onSelectionChanged: (s) {
                setState(() => selectedSchool = s.first);
                store.setLocation(
                  name: store.cityName,
                  lat: store.latitude,
                  lng: store.longitude,
                  school: selectedSchool,
                );
              },
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'পিনপয়েন্ট স্থানাঙ্ক (GPS Latitude / Longitude)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _labelCtrl,
                    decoration: const InputDecoration(
                      labelText: 'স্থানের নাম (ঐচ্ছিক)',
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _latCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'অক্ষাংশ (Lat)',
                            filled: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _lngCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'দ্রাঘিমাংশ (Lng)',
                            filled: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => _applyPinpoint(store),
                    icon: const Icon(Icons.my_location),
                    label: const Text('পিনপয়েন্ট অবস্থান সেট করুন'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'শহর বেছে নিন',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            ...AppStore.cities.map((c) {
              final selected = store.cityName == c.name;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.green.withOpacity(.35) : AppTheme.surface,
                  borderRadius: BorderRadius.circular(15),
                  border: selected
                      ? Border.all(color: AppTheme.mint.withOpacity(.5))
                      : null,
                ),
                child: ListTile(
                  leading: const Icon(Icons.location_on, color: AppTheme.mint),
                  title: Text(
                    c.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${bn(c.lat.toStringAsFixed(4))}, ${bn(c.lng.toStringAsFixed(4))}',
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  trailing: selected
                      ? const Icon(Icons.check_circle, color: AppTheme.mint)
                      : null,
                  onTap: () {
                    _labelCtrl.text = c.name;
                    _latCtrl.text = c.lat.toStringAsFixed(4);
                    _lngCtrl.text = c.lng.toStringAsFixed(4);
                    store.setLocation(
                      name: c.name,
                      lat: c.lat,
                      lng: c.lng,
                      school: selectedSchool,
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
