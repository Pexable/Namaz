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
  late final TextEditingController _mapsInputCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _labelCtrl;
  bool _initializedFromStore = false;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    selectedSchool = 'হানাফী';
    _mapsInputCtrl = TextEditingController();
    _latCtrl = TextEditingController(text: '23.1634');
    _lngCtrl = TextEditingController(text: '89.2182');
    _labelCtrl = TextEditingController(text: 'পিনপয়েন্ট অবস্থান');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromStore) return;
    final store = AppStoreProvider.of(context);
    selectedSchool = store.madhhab;
    _labelCtrl.text = store.cityName;
    _latCtrl.text = store.latitude.toStringAsFixed(4);
    _lngCtrl.text = store.longitude.toStringAsFixed(4);
    _mapsInputCtrl.text =
        '${store.latitude.toStringAsFixed(4)}, ${store.longitude.toStringAsFixed(4)}';
    _initializedFromStore = true;
  }

  @override
  void dispose() {
    _mapsInputCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  void _parseGoogleMapsInput() {
    final raw = _mapsInputCtrl.text.trim();
    if (raw.isEmpty) return;

    final matches = RegExp(r'(-?\d+(?:\.\d+)?)').allMatches(raw).toList();
    if (matches.length >= 2) {
      final lat = double.tryParse(matches[0].group(0) ?? '');
      final lng = double.tryParse(matches[1].group(0) ?? '');
      if (lat != null &&
          lng != null &&
          lat >= -90 &&
          lat <= 90 &&
          lng >= -180 &&
          lng <= 180) {
        setState(() {
          _latCtrl.text = lat.toStringAsFixed(4);
          _lngCtrl.text = lng.toStringAsFixed(4);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('স্থানাঙ্ক শনাক্ত হয়েছে — নিচে সেট বাটনে চাপ দিন'),
          ),
        );
        return;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('সঠিক অক্ষাংশ ও দ্রাঘিমাংশ বা গুগল ম্যাপস লিংক দিন'),
      ),
    );
  }

  void _applyPinpoint(AppStore store) {
    final lat = double.tryParse(_latCtrl.text.trim());
    final lng = double.tryParse(_lngCtrl.text.trim());
    if (lat == null ||
        lng == null ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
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
      const SnackBar(
        content: Text('পিনপয়েন্ট অবস্থান ও নামাজের সময়সূচি আপডেট হয়েছে'),
      ),
    );
  }

  Future<void> _useGps(AppStore store) async {
    setState(() => _locating = true);
    final error = await store.detectLocation();
    if (!mounted) return;
    setState(() => _locating = false);
    if (error == null) {
      _labelCtrl.text = store.cityName;
      _latCtrl.text = store.latitude.toStringAsFixed(4);
      _lngCtrl.text = store.longitude.toStringAsFixed(4);
      _mapsInputCtrl.text =
          '${store.latitude.toStringAsFixed(4)}, ${store.longitude.toStringAsFixed(4)}';
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'অবস্থান ও সময়সূচি আপডেট হয়েছে')),
    );
  }

  String _fmtTime(DateTime dt) {
    final h24 = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '${bn(h12.toString())}:${bn(m)} $period';
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final schedule = store.computePrayers(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('অবস্থান ও নামাজের সময়সূচি')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'পিনপয়েন্ট অবস্থান নির্ধারণ',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'গুগল ম্যাপস থেকে পিনপয়েন্ট স্থানাঙ্ক নিয়ে সেই অনুযায়ী নামাজের সময়সূচি দেখুন',
              style: TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _locating ? null : () => _useGps(store),
              icon: const Icon(Icons.gps_fixed),
              label: Text(
                _locating
                    ? 'অবস্থান খোঁজা হচ্ছে…'
                    : 'স্বয়ংক্রিয়ভাবে আমার অবস্থান নিন (GPS)',
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.green.withOpacity(.35),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.mint.withOpacity(.45)),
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
                  const SizedBox(height: 8),
                  Text(
                    'সূর্যোদয়: ${_fmtTime(schedule.sunrise)} • সূর্যাস্ত: ${_fmtTime(schedule.sunset)}',
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                    'নির্বাচিত অবস্থানের নামাজের সময়সূচি',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  ...schedule.prayers.map((slot) {
                    final isCurrent = slot.name == schedule.currentPrayer.name;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? AppTheme.green.withOpacity(.35)
                            : Colors.black12,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(slot.icon, color: AppTheme.mint, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              slot.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isCurrent ? AppTheme.mint : Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            '${_fmtTime(slot.start)} – ${_fmtTime(slot.end)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  }),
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
                store.setMadhhab(selectedSchool);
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
                    'গুগল ম্যাপস পিনপয়েন্ট স্থানাঙ্ক',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'গুগল ম্যাপস থেকে কপি করা স্থানাঙ্ক (যেমন: 23.1634, 89.2182) বা লিংক এখানে পেস্ট করুন:',
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _mapsInputCtrl,
                          decoration: const InputDecoration(
                            hintText: '23.1634, 89.2182 বা ম্যাপস লিংক',
                            filled: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _parseGoogleMapsInput,
                        child: const Text('শনাক্ত করুন'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _labelCtrl,
                    decoration: const InputDecoration(
                      labelText: 'স্থানের নাম',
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
                    label: const Text('পিনপয়েন্ট অবস্থান ও সময়সূচি সেট করুন'),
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
                  color: selected
                      ? AppTheme.green.withOpacity(.35)
                      : AppTheme.surface,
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
                    _mapsInputCtrl.text =
                        '${c.lat.toStringAsFixed(4)}, ${c.lng.toStringAsFixed(4)}';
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
