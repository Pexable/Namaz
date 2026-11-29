import 'dart:async';
import 'package:flutter/material.dart';
import '../models/prayer_times.dart';
import '../services/prayer_service.dart';
import '../utils/bn.dart';
import '../theme/app_theme.dart';
import '../widgets/section_title.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  PrayerTimes prayer = PrayerTimes.fallback();
  Timer? timer;
  DateTime now = DateTime.now();
  final Set<String> completed = {};
  bool loading = true;
  final names = const {'Fajr':'ফজর','Dhuhr':'যোহর','Asr':'আসর','Maghrib':'মাগরিব','Isha':'ইশা'};
  @override
  void initState() { super.initState(); _load(); timer = Timer.periodic(const Duration(seconds: 1), (_) { if(mounted) setState(()=>now=DateTime.now()); }); }
  Future<void> _load() async { final p = await PrayerService().fetchToday(); if(mounted) setState(() { prayer=p; loading=false; }); }
  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  DateTime _at(String key) {
    final t = prayer.times[key] ?? '00:00'; final parts=t.split(':');
    return DateTime(now.year,now.month,now.day,int.tryParse(parts[0])??0,int.tryParse(parts[1])??0);
  }
  String get currentPrayer {
    final keys=['Fajr','Dhuhr','Asr','Maghrib','Isha'];
    for (var i=keys.length-1;i>=0;i--) { if(now.isAfter(_at(keys[i]))) return keys[i]; }
    return 'Isha';
  }
  String get nextPrayer {
    final keys=['Fajr','Dhuhr','Asr','Maghrib','Isha'];
    for(final k in keys) { if(now.isBefore(_at(k))) return k; }
    return 'Fajr';
  }
  String get remaining {
    var target=_at(nextPrayer);
    if(target.isBefore(now)) target=target.add(const Duration(days:1));
    final d=target.difference(now);
    return '${bn(d.inHours.toString().padLeft(2,'0'))}:${bn((d.inMinutes%60).toString().padLeft(2,'0'))}:${bn((d.inSeconds%60).toString().padLeft(2,'0'))}';
  }
  @override
  Widget build(BuildContext context) {
    final date=DateTime.now();
    return RefreshIndicator(onRefresh:_load, child: ListView(padding: const EdgeInsets.fromLTRB(18,12,18,28), children:[
      Row(children:[const Icon(Icons.nights_stay,color:AppTheme.mint,size:28),const SizedBox(width:9),const Text('নূর ডেইলি',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const Spacer(),IconButton(onPressed:_load,icon:const Icon(Icons.refresh))]),
      const SizedBox(height:12),
      Text(prayer.hijriDate,style:const TextStyle(color:AppTheme.mint,fontWeight:FontWeight.w600)),
      Text(banglaDate(date),style:const TextStyle(color:AppTheme.muted)),
      const SizedBox(height:18),
      Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF205B43),Color(0xFF172B23)]),borderRadius:BorderRadius.circular(26)),child:Column(children:[
        const Text('পরবর্তী ওয়াক্ত',style:TextStyle(color:Colors.white70)),
        const SizedBox(height:6),
        Text(names[nextPrayer]??'ফজর',style:const TextStyle(fontSize:27,fontWeight:FontWeight.bold)),
        const SizedBox(height:12),
        SizedBox(height:94,width:220,child:CustomPaint(painter:ArcPainter(),child:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Text('শেষ হতে বাকি',style:TextStyle(color:Colors.white70,fontSize:12)),Text(remaining,style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold,letterSpacing:1.3))])))),
        const SizedBox(height:8),
        const Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.location_on_outlined,size:16),SizedBox(width:4),Text('Jessore, Bangladesh')]),
        const SizedBox(height:5),
        Text('সূর্যোদয় ${clock12(prayer.times['Sunrise']??'06:19')}   •   সূর্যাস্ত ${clock12(prayer.times['Maghrib']??'17:15')}',style:const TextStyle(color:Colors.white70,fontSize:12)),
      ])),
      const SizedBox(height:14),
      Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:const Color(0xFF263B30),borderRadius:BorderRadius.circular(18)),child:const Row(children:[Icon(Icons.auto_awesome,color:AppTheme.mint),SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('আজকের দুরুদ',style:TextStyle(fontWeight:FontWeight.bold)),Text('اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',style:TextStyle(fontSize:17)),Text('প্রিয় নবী ﷺ-এর ওপর বেশি বেশি দরুদ পাঠ করুন।',style:TextStyle(color:Colors.white70,fontSize:12))]))])),
      const SectionTitle('আজকের নামাজ'),
      ...names.entries.map((e){
        final key=e.key; final time=prayer.times[key]??'--:--';
        final isCurrent=key==currentPrayer;
        return Container(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.symmetric(horizontal:14,vertical:11),decoration:BoxDecoration(color:isCurrent?AppTheme.green.withOpacity(.22):AppTheme.surface,borderRadius:BorderRadius.circular(15),border:isCurrent?Border.all(color:AppTheme.green):null),child:Row(children:[
          Icon(isCurrent?Icons.radio_button_checked:Icons.circle_outlined,color:isCurrent?AppTheme.mint:AppTheme.muted,size:19),const SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e.value,style:const TextStyle(fontWeight:FontWeight.w600)),Text(isCurrent?'চলমান ওয়াক্ত':'নামাজের সময়',style:const TextStyle(color:AppTheme.muted,fontSize:11))])),
          Text(clock12(time),style:const TextStyle(fontWeight:FontWeight.bold)),
          Checkbox(value:completed.contains(key),onChanged:(v)=>setState(()=>v==true?completed.add(key):completed.remove(key)),activeColor:AppTheme.green),
        ]));
      }),
      Row(children:[
        Expanded(child:OutlinedButton.icon(onPressed:()=>_message('অ্যালার্ম সেটিংস শিগগিরই যুক্ত হবে।'),icon:const Icon(Icons.alarm),label:const Text('অ্যালার্ম'))),
        const SizedBox(width:10),
        Expanded(child:OutlinedButton.icon(onPressed:()=>_message('ইসলামিক ক্যালেন্ডার শিগগিরই যুক্ত হবে।'),icon:const Icon(Icons.calendar_month),label:const Text('ক্যালেন্ডার'))),
      ]),
      const SectionTitle('আজকের আমল'),
      LinearProgressIndicator(value:completed.length/5,minHeight:9,borderRadius:BorderRadius.circular(8),backgroundColor:Colors.white12,color:AppTheme.mint),
      const SizedBox(height:8),
      Text('${bn('${completed.length}')} / ৫ ওয়াক্ত নামাজ সম্পন্ন',style:const TextStyle(color:AppTheme.muted)),
      if(loading) const Padding(padding:EdgeInsets.all(12),child:Text('নামাজের সময় আপডেট হচ্ছে…',textAlign:TextAlign.center)),
    ]));
  }
  void _message(String s)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));
}
class ArcPainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size){
    final p=Paint()..color=Colors.white24..style=PaintingStyle.stroke..strokeWidth=8..strokeCap=StrokeCap.round;
    canvas.drawArc(Rect.fromLTWH(8,8,size.width-16,size.height*1.8),3.14,3.14,false,p);
    final q=Paint()..color=AppTheme.mint..style=PaintingStyle.stroke..strokeWidth=8..strokeCap=StrokeCap.round;
    canvas.drawArc(Rect.fromLTWH(8,8,size.width-16,size.height*1.8),3.14,1.55,false,q);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}
