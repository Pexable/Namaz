# Noor Daily — Flutter Islamic Companion

বাংলা-প্রথম ইসলামিক দৈনন্দিন অ্যাপের Flutter প্রজেক্ট। ডার্ক সবুজ/চারকোল UI, পাঁচটি নেভিগেশন ট্যাব, নামাজের সময়, লাইভ কাউন্টডাউন, আমল ট্র্যাকিং, কুরআন/দোয়া ব্রাউজিং এবং GitHub Actions APK workflow অন্তর্ভুক্ত।

## Run locally
1. Flutter stable SDK (3.24+ recommended) ইনস্টল করুন।
2. `flutter pub get`
3. `flutter create . --platforms=android --org com.noordaily` (প্রথমবার Android scaffold তৈরি করতে)
4. `flutter run`

## Prayer time source
`lib/services/prayer_service.dart` Aladhan API-এর `timingsByCity` endpoint ব্যবহার করে (Jessore, Bangladesh; method 1 / University of Islamic Sciences, Karachi)। নেটওয়ার্ক ব্যর্থ হলে ডেমো fallback সময় দেখায়। শহর/পদ্ধতি পরিবর্তনের জন্য service-এর default values সম্পাদনা করুন। API-র সময় স্থানীয় মসজিদের সময়ের সঙ্গে যাচাই করে নেবেন; calculation method ও Asr madhhab ভেদে সময় আলাদা হতে পারে।

## Build APK
GitHub repository-তে push করলে `.github/workflows/flutter_apk.yml` workflow debug ও release APK build করে Actions artifact হিসেবে আপলোড করবে। Release APK এখানে unsigned; Play Store-এ প্রকাশের আগে নিজের upload keystore দিয়ে signing configure করতে হবে।

## Notes
- অ্যাপের UI ও offline fallback কাজ করে; API-ভিত্তিক prayer time পেতে internet permission আছে।
- কিবলা কম্পাস, notification scheduling, cloud sync/login, audio recitation ও পূর্ণ অনুবাদ/তাফসীরের জন্য আলাদা platform integration এবং যাচাইকৃত কনটেন্ট দরকার। এই প্রজেক্টে সংশ্লিষ্ট navigation/feature entry points দেওয়া আছে; ভুল ধর্মীয় তথ্য এড়াতে অসম্পূর্ণ কনটেন্টকে পূর্ণাঙ্গ বলে দেখানো হয়নি।
