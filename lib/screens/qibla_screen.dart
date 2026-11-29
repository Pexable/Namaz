import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../data/app_store.dart';
import '../data/islamic.dart';
import '../theme/app_theme.dart';
import '../utils/bn.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<MagnetometerEvent>? _magSub;
  List<double>? _gravity;
  List<double>? _magnet;
  double? _heading;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _accelSub = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
        .listen((e) {
      _gravity = _smooth(_gravity, [e.x, e.y, e.z]);
      _update();
    }, onError: (_) => _fail());
    _magSub = magnetometerEventStream(samplingPeriod: SensorInterval.uiInterval)
        .listen((e) {
      _magnet = _smooth(_magnet, [e.x, e.y, e.z]);
      _update();
    }, onError: (_) => _fail());
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _magSub?.cancel();
    super.dispose();
  }

  void _fail() {
    if (mounted) setState(() => _failed = true);
  }

  List<double> _smooth(List<double>? old, List<double> next) {
    if (old == null) return next;
    return List.generate(3, (i) => old[i] + 0.15 * (next[i] - old[i]));
  }

  List<double> _cross(List<double> a, List<double> b) => [
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
      ];

  /// ফোনের ওপরের দিক উত্তর থেকে কত ডিগ্রিতে আছে তা বের করে।
  void _update() {
    final a = _gravity;
    final m = _magnet;
    if (a == null || m == null || !mounted) return;
    final east = _cross(m, a);
    final north = _cross(a, east);
    final eastLen = math.sqrt(east.fold<double>(0, (s, v) => s + v * v));
    final northLen = math.sqrt(north.fold<double>(0, (s, v) => s + v * v));
    if (eastLen < 0.1 || northLen < 0.1) return;
    final angle = math.atan2(east[1] / eastLen, north[1] / northLen);
    setState(() => _heading = (angle * 180 / math.pi + 360) % 360);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreProvider.of(context);
    final qibla = qiblaBearing(store.latitude, store.longitude);
    final heading = _heading;
    final turn = heading == null ? 0.0 : (qibla - heading + 540) % 360 - 180;
    final aligned = heading != null && turn.abs() <= 5;

    return Scaffold(
      appBar: AppBar(title: const Text('ক্বিবলা')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(store.cityName, textAlign: TextAlign.center),
            Text(
              'উত্তর থেকে ক্বিবলা ${bn(qibla.toStringAsFixed(1))}°',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 30),
            if (_failed)
              const Text(
                'এই ফোনে কম্পাস সেন্সর পাওয়া যায়নি। ওপরের কোণটি অন্য কম্পাসে মিলিয়ে নিন।',
                textAlign: TextAlign.center,
              )
            else if (heading == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              Center(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.surface,
                    border: Border.all(
                      color: aligned ? AppTheme.mint : Colors.white24,
                      width: 4,
                    ),
                  ),
                  child: Transform.rotate(
                    angle: turn * math.pi / 180,
                    child: Icon(
                      Icons.navigation,
                      size: 160,
                      color: aligned ? AppTheme.mint : Colors.white70,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                aligned
                    ? 'আপনি ক্বিবলামুখী'
                    : turn > 0
                        ? 'ডান দিকে ঘুরুন'
                        : 'বাম দিকে ঘুরুন',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'ফোন সমতল করে ধরুন। চুম্বক ও লোহা থেকে দূরে থাকুন। দিক ভুল মনে হলে ফোনটি ইংরেজি 8 আকারে কয়েকবার ঘোরান।',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
