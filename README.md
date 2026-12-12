# محوّل التواريخ: هجري • قبطي • ميلادي / Date Converter

![screenshot](docs/screenshot.png)

---

## العربية

### ما هو المشروع

تطبيق أندرويد أوفلاين لتحويل التواريخ بين ثلاثة تقويمات: هجري، قبطي، وميلادي. عربي RTL، بدون سيرفر وبدون إنترنت وبدون تتبع. الواجهة صفحة HTML واحدة محفوظة في أصول التطبيق (`app/src/main/assets/index.html`)، والتطبيق نفسه WebView بيفتحها.

الصورة اللي فوق من التشغيل الفعلي للواجهة في Chrome: تاريخ اليوم 12 ديسمبر 2026 = 3 رجب 1448 هـ = 3 كيهك 1743 ق.ش، مع لوحة التحويل وجدول السنة.

### اللي بيعمل

- شاشة «اليوم» بتعرض التاريخ في التقويمات الثلاثة مع اسم اليوم.
- تحويل في الاتجاهين: تكتب تاريخ في أي تقويم وتشوف الباقي.
- جدول سنة كاملة بالتقويم القبطي أو الهجري: بداية الشهر ونهايته وعدد الأيام.
- تقويم أم القرى للهجري (أطوال الشهور 1366 إلى 1500 هـ) مع خيار التقويم الحسابي.
- الواجهة ملف واحد مكتفي بذاته، بيتفتح في أي متصفح.
- تطبيق أندرويد من نفس الملف: `app/` فيه المصدر، و`build.sh` بيبني الـ APK بأدوات Android مباشرة (aapt2 ثم javac ثم d8 ثم zipalign ثم apksigner) بدون Gradle.

### التشغيل

```bash
# تجربة سريعة في المتصفح
open app/src/main/assets/index.html      # أو افتح الملف من مدير الملفات

# للتجربة على خادم محلي
python3 -m http.server 8080              # من داخل مجلد app/src/main/assets

# بناء الـ APK (يحتاج Android SDK وأدواته)
./build.sh
```

المستودع ده فيه نسخة الأندرويد والملف المبني جواها. مجلد `web/` اللي بيوصفه `README-original.md` (مصادر الـ HTML وأدوات البناء والاختبار) مش موجود هنا، الموجود الملف المبني فقط.

### اللي اتجرّب واللي ما اتجرّبش

اتجرّب هنا في 12 ديسمبر 2026 على لينكس:

- خدمت `app/src/main/assets/index.html` على خادم محلي وفتحته في Chrome headless وصورته. الصورة فوق من التشغيل الفعلي، والتاريخ المعروض هو تاريخ اليوم في بيئة التشغيل.
- الواجهة اشتغلت بالكامل في المتصفح: بطاقة اليوم، لوحة التحويل، جدول السنة.

ما اتجرّبش:

- بناء الـ APK هنا: مافيش Android SDK في بيئة التشغيل، و`build.sh` ما اتشغّلش.
- مافيش جهاز أندرويد حقيقي ولا محاكي في الجلسة دي.
- مجموعة اختبارات `verify.mjs` اللي بيوصفها `README-original.md` مش موجودة في المستودع، فما اتنفذتش.
- التقويمات مبنية على قواعد معروفة، لكن ما فيش مقارنة آلية هنا مع تقويم رسمي خارجي.

### الملفات الجاهزة على Drive

https://drive.google.com/drive/folders/1B4wK5UuJG3Q_nv2DCJ_2Ba9elFYNXczj

- `date-converter-source.zip` نسخة كاملة بالمصادر

---

## English

### What this is

An offline Android app that converts dates between three calendars: Hijri, Coptic and Gregorian. Arabic RTL, no server, no internet, no tracking. The interface is a single HTML page stored in the app assets (`app/src/main/assets/index.html`), and the app is a WebView that opens it.

The image above is a real run of that interface in Chrome: today, 12 December 2026, shown as 3 Rajab 1448 AH and 3 Kiahk 1743 AM, with the conversion panel and the year table.

### What works

- A "today" card showing the date in all three calendars with the weekday.
- Conversion in both directions: type a date in any calendar and see the others.
- A full-year table in either the Coptic or the Hijri calendar: month start, month end and day count.
- Umm al-Qura month lengths for Hijri (1366 to 1500 AH), with a tabular Hijri option.
- A self-contained single-file interface that opens in any browser.
- An Android app from the same file: `app/` holds the source and `build.sh` builds the APK with the Android tools directly (aapt2, javac, d8, zipalign, apksigner), no Gradle.

### How to run

```bash
# quick look in a browser
open app/src/main/assets/index.html

# or serve it locally
python3 -m http.server 8080              # run inside app/src/main/assets

# build the APK (needs the Android SDK tools)
./build.sh
```

This repository holds the Android build and the bundled HTML. The `web/` folder described in `README-original.md` (the HTML sources, build and test tools) is not here; only the built file is.

### What was tested and what was not

Tested here on December 12, 2026, on Linux:

- Served `app/src/main/assets/index.html` from a local server, opened it in headless Chrome and captured it. The image above is that run, and the date shown is the run date.
- The interface worked fully in the browser: today card, conversion panel, year table.

Not tested:

- Building the APK here: there is no Android SDK in this environment, and `build.sh` was not run.
- No real Android device and no emulator in this session.
- The `verify.mjs` test suite described in `README-original.md` is not in this repository, so it was not run.
- The calendars follow known rules, but no automated comparison against an external official calendar was done here.

### Files on Drive

https://drive.google.com/drive/folders/1B4wK5UuJG3Q_nv2DCJ_2Ba9elFYNXczj

- `date-converter-source.zip`: the full source build
