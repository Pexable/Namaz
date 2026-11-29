import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class ZakatScreen extends StatefulWidget {
  const ZakatScreen({super.key});

  @override
  State<ZakatScreen> createState() => _ZakatScreenState();
}

class _ZakatScreenState extends State<ZakatScreen> {
  static const double goldNisabBhori = 7.5;
  static const double silverNisabBhori = 52.5;

  final _cash = TextEditingController();
  final _bank = TextEditingController();
  final _goldBhori = TextEditingController();
  final _goldPrice = TextEditingController();
  final _silverBhori = TextEditingController();
  final _silverPrice = TextEditingController();
  final _business = TextEditingController();
  final _receivable = TextEditingController();
  final _debt = TextEditingController();

  bool _silverNisab = true;
  String? _error;
  ({double assets, double net, double nisab, double zakat})? _result;

  @override
  void dispose() {
    for (final c in [
      _cash, _bank, _goldBhori, _goldPrice, _silverBhori,
      _silverPrice, _business, _receivable, _debt,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// বাংলা বা ইংরেজি সংখ্যা ও কমা গ্রহণ করে। খালি ঘর = ০, ভুল লেখা = null।
  double? _read(TextEditingController c) {
    var text = c.text.replaceAll(',', '').replaceAll(' ', '');
    const digits = '০১২৩৪৫৬৭৮৯';
    for (var i = 0; i < 10; i++) {
      text = text.replaceAll(digits[i], '$i');
    }
    if (text.isEmpty) return 0;
    final value = double.tryParse(text);
    if (value == null || !value.isFinite || value < 0) return null;
    return value;
  }

  void _fail(String message) {
    setState(() {
      _error = message;
      _result = null;
    });
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    final cash = _read(_cash);
    final bank = _read(_bank);
    final goldBhori = _read(_goldBhori);
    final goldPrice = _read(_goldPrice);
    final silverBhori = _read(_silverBhori);
    final silverPrice = _read(_silverPrice);
    final business = _read(_business);
    final receivable = _read(_receivable);
    final debt = _read(_debt);

    if (cash == null || bank == null || goldBhori == null ||
        goldPrice == null || silverBhori == null || silverPrice == null ||
        business == null || receivable == null || debt == null) {
      _fail('শুধু সংখ্যা লিখুন');
      return;
    }
    if (goldBhori > 0 && goldPrice == 0) {
      _fail('প্রতি ভরি স্বর্ণের দাম লিখুন');
      return;
    }
    if (silverBhori > 0 && silverPrice == 0) {
      _fail('প্রতি ভরি রূপার দাম লিখুন');
      return;
    }
    final nisabPrice = _silverNisab ? silverPrice : goldPrice;
    if (nisabPrice == 0) {
      _fail(_silverNisab
          ? 'নিসাব হিসাবের জন্য প্রতি ভরি রূপার দাম লিখুন'
          : 'নিসাব হিসাবের জন্য প্রতি ভরি স্বর্ণের দাম লিখুন');
      return;
    }

    final assets = cash + bank + goldBhori * goldPrice +
        silverBhori * silverPrice + business + receivable;
    final net = assets - debt > 0 ? assets - debt : 0.0;
    final nisab =
        nisabPrice * (_silverNisab ? silverNisabBhori : goldNisabBhori);
    setState(() {
      _error = null;
      _result = (
        assets: assets,
        net: net,
        nisab: nisab,
        zakat: net >= nisab ? net * 0.025 : 0.0,
      );
    });
  }

  String _money(double v) => '৳${bn(v.toStringAsFixed(2))}';

  Widget _field(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9০-৯.,]')),
          ],
          onChanged: (_) {
            if (_result != null) setState(() => _result = null);
          },
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: const Text('যাকাত ক্যালকুলেটর')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('নিসাব নির্ধারণ', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('রূপা ৫২.৫ ভরি')),
                  ButtonSegment(value: false, label: Text('স্বর্ণ ৭.৫ ভরি')),
                ],
                selected: {_silverNisab},
                onSelectionChanged: (s) => setState(() {
                  _silverNisab = s.first;
                  _result = null;
                }),
              ),
              const SizedBox(height: 16),
              _field(_cash, 'হাতে নগদ টাকা'),
              _field(_bank, 'ব্যাংক ও মোবাইল ব্যাংকিং-এর টাকা'),
              _field(_goldBhori, 'স্বর্ণ (ভরি)'),
              _field(_goldPrice, 'প্রতি ভরি স্বর্ণের বর্তমান দাম (টাকা)'),
              _field(_silverBhori, 'রূপা (ভরি)'),
              _field(_silverPrice, 'প্রতি ভরি রূপার বর্তমান দাম (টাকা)'),
              _field(_business, 'ব্যবসার পণ্যের বর্তমান মূল্য'),
              _field(_receivable, 'ফেরত পাওয়ার আশা আছে এমন পাওনা ও বিনিয়োগ'),
              _field(_debt, 'পরিশোধযোগ্য ঋণ (বাদ যাবে)'),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _calculate,
                child: const Text('হিসাব করুন'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.orangeAccent)),
              ],
              if (result != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _row('মোট সম্পদ', _money(result.assets)),
                      _row('ঋণ বাদে সম্পদ', _money(result.net)),
                      _row('নিসাব', _money(result.nisab)),
                      const Divider(),
                      _row('প্রদেয় যাকাত (২.৫%)', _money(result.zakat)),
                      if (result.net < result.nisab)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            'সম্পদ নিসাবের কম, তাই যাকাত ফরজ নয়।',
                            style: TextStyle(color: AppTheme.mint),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Text(
                'যাকাত ফরজ হতে নিসাব পরিমাণ সম্পদের ওপর এক চান্দ্র বছর অতিবাহিত হতে হয়। বিশেষ ক্ষেত্রে অভিজ্ঞ আলেমের পরামর্শ নিন।',
                style: TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
