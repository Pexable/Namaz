import 'dart:math' as math;

import 'package:android_intent_plus/android_intent.dart';

import '../utils/bn.dart';

/// অ্যাপ শেয়ার করার সময় যে লিংক যাবে। নিজের ডাউনলোড লিংক থাকলে এখানে বদলান।
const String appShareLink = 'https://github.com/Pexable/Namaz';

const List<String> weekdayNames = [
  'সোমবার', 'মঙ্গলবার', 'বুধবার', 'বৃহস্পতিবার', 'শুক্রবার', 'শনিবার', 'রবিবার',
];

const List<String> gregorianMonths = [
  'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
  'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
];

const List<String> banglaMonths = [
  'বৈশাখ', 'জ্যৈষ্ঠ', 'আষাঢ়', 'শ্রাবণ', 'ভাদ্র', 'আশ্বিন',
  'কার্তিক', 'অগ্রহায়ণ', 'পৌষ', 'মাঘ', 'ফাল্গুন', 'চৈত্র',
];

const List<String> hijriMonths = [
  'মুহাররম', 'সফর', 'রবিউল আউয়াল', 'রবিউস সানি', 'জমাদিউল আউয়াল',
  'জমাদিউস সানি', 'রজব', 'শাবান', 'রমজান', 'শাওয়াল', 'জিলকদ', 'জিলহজ',
];

class SimpleDate {
  final int day;
  final int month; // ১ থেকে শুরু
  final int year;
  const SimpleDate(this.day, this.month, this.year);
}

bool _isLeap(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

/// বাংলাদেশের সংশোধিত বাংলা বর্ষপঞ্জি (২০১৯)।
SimpleDate banglaDate(DateTime date) {
  final today = DateTime.utc(date.year, date.month, date.day);
  var startYear = date.year;
  if (today.isBefore(DateTime.utc(date.year, 4, 14))) startYear--;
  var rest = today.difference(DateTime.utc(startYear, 4, 14)).inDays;
  final lengths = [
    31, 31, 31, 31, 31, 31, 30, 30, 30, 30, _isLeap(startYear + 1) ? 30 : 29, 30,
  ];
  var month = 0;
  while (rest >= lengths[month]) {
    rest -= lengths[month];
    month++;
  }
  return SimpleDate(rest + 1, month + 1, startYear - 593);
}

/// গাণিতিক হিজরি তারিখ। চাঁদ দেখার ওপর নির্ভর করে [offset] দিয়ে সমন্বয় করা যায়।
SimpleDate hijriDate(DateTime date, int offset) {
  final days = DateTime.utc(date.year, date.month, date.day + offset)
      .difference(DateTime.utc(1970, 1, 1))
      .inDays;
  final jd = days + 2440588;
  var l = jd - 1948440 + 10632;
  final n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final month = (24 * l) ~/ 709;
  final day = l - (709 * month) ~/ 24;
  final year = 30 * n + j - 30;
  return SimpleDate(day, month, year);
}

String gregorianText(DateTime d) =>
    '${bnInt(d.day)} ${gregorianMonths[d.month - 1]} ${bnInt(d.year)}';

String banglaText(DateTime d) {
  final b = banglaDate(d);
  return '${bnInt(b.day)} ${banglaMonths[b.month - 1]} ${bnInt(b.year)} বঙ্গাব্দ';
}

String hijriText(DateTime d, int offset) {
  final h = hijriDate(d, offset);
  return '${bnInt(h.day)} ${hijriMonths[h.month - 1]} ${bnInt(h.year)} হিজরি';
}

/// উত্তর দিক থেকে ঘড়ির কাঁটার দিকে কাবার কোণ (ডিগ্রি)।
double qiblaBearing(double lat, double lng) {
  const rad = math.pi / 180.0;
  const kaabaLat = 21.4225 * rad;
  const kaabaLng = 39.8262 * rad;
  final p = lat * rad;
  final dl = kaabaLng - lng * rad;
  final y = math.sin(dl) * math.cos(kaabaLat);
  final x = math.cos(p) * math.sin(kaabaLat) -
      math.sin(p) * math.cos(kaabaLat) * math.cos(dl);
  return (math.atan2(y, x) / rad + 360.0) % 360.0;
}

/// ১২ ঘণ্টার ঘড়ি, বাংলা সংখ্যায়।
String clock(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final hh = h.toString().padLeft(2, '0');
  final mm = t.minute.toString().padLeft(2, '0');
  return bn('$hh:$mm');
}

String countdown(Duration d) {
  final safe = d.isNegative ? Duration.zero : d;
  final h = safe.inHours.toString().padLeft(2, '0');
  final m = (safe.inMinutes % 60).toString().padLeft(2, '0');
  final s = (safe.inSeconds % 60).toString().padLeft(2, '0');
  return bn('$h:$m:$s');
}

/// ফোনের ঘড়ি অ্যাপে অ্যালার্ম খোলে। সফল হলে true।
Future<bool> openSystemAlarm(DateTime time, String label) async {
  try {
    await AndroidIntent(
      action: 'android.intent.action.SET_ALARM',
      arguments: <String, dynamic>{
        'android.intent.extra.alarm.HOUR': time.hour,
        'android.intent.extra.alarm.MINUTES': time.minute,
        'android.intent.extra.alarm.MESSAGE': label,
        'android.intent.extra.alarm.SKIP_UI': false,
      },
    ).launch();
    return true;
  } catch (_) {
    return false;
  }
}

/// ফোনের শেয়ার তালিকা খোলে। সফল হলে true।
Future<bool> shareText(String text) async {
  try {
    await AndroidIntent(
      action: 'android.intent.action.SEND',
      type: 'text/plain',
      arguments: <String, dynamic>{'android.intent.extra.TEXT': text},
    ).launchChooser('শেয়ার করুন');
    return true;
  } catch (_) {
    return false;
  }
}
