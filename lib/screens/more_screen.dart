import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(18),children:[
    const Text('অন্যান্য',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
    const SizedBox(height:16),
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF205B43),Color(0xFF172B23)]),borderRadius:BorderRadius.circular(22)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const CircleAvatar(radius:28,backgroundColor:Colors.white24,child:Icon(Icons.person_outline,size:32)),
      const SizedBox(height:12),const Text('আপনার অ্যাকাউন্ট',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
      const Text('লগইন করে আপনার আমল ও বুকমার্ক সিঙ্ক করুন।',style:TextStyle(color:Colors.white70)),
      const SizedBox(height:14),FilledButton.icon(onPressed:()=>_info(context,'লগইন ও ক্লাউড সিঙ্কের জন্য নিরাপদ ব্যাকএন্ড/API প্রয়োজন।'),icon:const Icon(Icons.login),label:const Text('লগইন / অ্যাকাউন্ট তৈরি')),
    ])),
    const SizedBox(height:18),
    _tile(context,Icons.sync,'প্রোগ্রেস সিঙ্ক','একাধিক ডিভাইসে তথ্য সংরক্ষণ'),
    _tile(context,Icons.workspace_premium,'প্রিমিয়াম / সাপোর্টার','অ্যাপ উন্নয়নে সহায়তা করুন'),
    _tile(context,Icons.settings,'সেটিংস','ভাষা, থিম ও পছন্দ'),
    _tile(context,Icons.info_outline,'অ্যাপ সম্পর্কে','নূর ডেইলি • সংস্করণ ১.০.০'),
    const SizedBox(height:18),
    const Center(child:Text('আল্লাহ আমাদের আমল কবুল করুন।',style:TextStyle(color:AppTheme.mint))),
  ]);
  Widget _tile(BuildContext c,IconData icon,String title,String sub)=>Card(child:ListTile(leading:Icon(icon,color:AppTheme.mint),title:Text(title),subtitle:Text(sub),trailing:const Icon(Icons.chevron_right),onTap:()=>_info(c,'$title ফিচারটি যুক্ত করতে প্রয়োজনীয় সার্ভিস কনফিগার করুন।')));
  void _info(BuildContext c,String s)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(s)));
}
