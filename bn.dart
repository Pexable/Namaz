const _digits = ['০','১','২','৩','৪','৫','৬','৭','৮','৯'];
String bn(String value) => value.split('').map((c) {
  final n = int.tryParse(c);
  return n == null ? c : _digits[n];
}).join();

String bnTime(String value) => bn(value);
const weekdays = ['সোমবার','মঙ্গলবার','বুধবার','বৃহস্পতিবার','শুক্রবার','শনিবার','রবিবার'];
const months = ['জানুয়ারি','ফেব্রুয়ারি','মার্চ','এপ্রিল','মে','জুন','জুলাই','আগস্ট','সেপ্টেম্বর','অক্টোবর','নভেম্বর','ডিসেম্বর'];
String banglaDate(DateTime d) => '${weekdays[d.weekday-1]}, ${bn('${d.day}')} ${months[d.month-1]} ${bn('${d.year}')}';
String clock12(String raw) {
  final p = raw.split(':');
  if (p.length < 2) return raw;
  var h = int.tryParse(p[0]) ?? 0;
  final m = p[1].split(' ').first;
  final suffix = h >= 12 ? 'PM' : 'AM';
  h = h % 12; if (h == 0) h = 12;
  return '${bn(h.toString().padLeft(2,'0'))}:${bn(m)} $suffix';
}
