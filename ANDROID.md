# CompLab على أندرويد

التطبيق يحزم ملفات الموقع كلها داخل الـ APK (بواسطة Capacitor 8) ويعمل دون إنترنت. ملفات الموقع نفسها لم تتغير.

| الملف | عمله |
| --- | --- |
| `capacitor.config.json` | اسم التطبيق ومعرّفه `com.complab.app` وإعدادات شاشة البداية |
| `native/native.js` | زر الرجوع، إخفاء شاشة البداية، لون أشرطة النظام |
| `scripts/build-www.mjs` | ينسخ الموقع إلى `www/` ويضيف سطر `native.js` وحده |
| `scripts/check-www.mjs` | يفحص سلامة النسخة قبل كل بناء |
| `scripts/make-icons.cjs` | يعيد رسم الأيقونة وشاشة البداية (عند تغيير الشعار فقط) |
| `android/` | مشروع أندرويد وملفات Gradle |

## البناء

يلزم Node 22 فأحدث، وJDK 21، وAndroid SDK 36 (يأتي مع Android Studio).

```bash
npm install
npm run apk
```

على Windows شغّل `npm run sync` ثم `cd android` ثم `gradlew.bat assembleDebug`.

الناتج: `android/app/build/outputs/apk/debug/app-debug.apk`

بعد أي تعديل على الموقع أعد `npm run apk`، أو `npm run sync` ثم شغّل من Android Studio.

## التثبيت على الهاتف

يلزم Android 7 فأحدث، ومساحة فارغة نحو 600 ميغابايت.

1. انقل ملف الـ APK إلى الهاتف وافتحه من مدير الملفات.
2. اسمح بالتثبيت من هذا المصدر حين يطلب النظام ذلك.
3. اضغط «تثبيت».

أو من الحاسوب مع تفعيل USB debugging:

```bash
adb install -r android/app/build/outputs/apk/debug/app-debug.apk
```

## قبل النشر في المتجر

هذه نسخة تجريبية موقّعة بمفتاح debug. النشر في Google Play يحتاج مفتاح توقيع خاصاً ونسخة AAB، ويحتاج نقل الكتب إلى Play Asset Delivery لأن الحجم يتجاوز حد الوحدة الأساسية.
