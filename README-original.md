# محوّل التواريخ — Hijri / Coptic / Gregorian date converter

Offline date converter for three calendars: Hijri (هجري), Coptic (قبطي, Anno Martyrum)
and Gregorian (ميلادي). Arabic RTL, no server, no network, no tracking.

Two builds from one engine:

| Build | Path | Result |
| --- | --- | --- |
| Web | `web/src` → `web/date-converter.html` | one self-contained HTML file (~29 KB) |
| Android | `android` | signed APK (~70 KB), WebView hosting the same HTML from assets |

## Contents

```
README.md
web/
  date-converter.html      built single-file app (open in any browser)
  src/ua_data.js           Umm al-Qura month lengths, 1366-1500 AH
  src/core.js              calendar engine (Gregorian, Julian, Coptic, tabular Hijri, Umm al-Qura)
  src/app.js               UI wiring (panels, today card, year table, method toggle)
  src/style.css            styles (RTL, responsive)
  src/index.template.html  shell with {{STYLE}}/{{DATA}}/{{CORE}}/{{APP}} placeholders
  src/build.py             inlines the parts into date-converter.html
  src/verify.mjs           anchor + round-trip + sweep test suite  (node verify.mjs)
  src/shoot.mjs            headless screenshots at phone/desktop sizes (puppeteer-core)
  src/interact.mjs         browser interaction tests
  src/cdp_test.mjs         the same tests driven over adb into the Android WebView
  src/android_test.mjs     puppeteer variant of the device test
  src/package.json         tooling dependency (puppeteer-core), not needed to run the app
android/
  app/src/main/AndroidManifest.xml
  app/src/main/java/com/instinct/dateconverter/MainActivity.java
  app/src/main/res/...      launcher icons (5 densities), splash drawable, strings, theme
  app/src/main/assets/index.html   the built web app, bundled
  build.sh                 aapt2 -> javac -> d8 -> zipalign -> apksigner (no Gradle)
  tools/make_icons.py      regenerates the launcher icon and splash logo with PIL
  keystore/debug.keystore  the key the shipped APK was signed with (keep it to allow updates)
```

## Calendar engines

Everything converts through the Julian Day Number, so a date → other calendar → back is
exact by construction.

- **Gregorian** — proleptic; before 1582 it is the proleptic Gregorian reckoning.
- **Coptic** — 12 months of 30 days + النسئ (5 days, 6 in leap years; leap when year mod 4 = 3),
  which keeps 1 Tout on 29 August (Julian) = 11 September, or 12 September in the year
  before a Gregorian leap year.
- **Hijri** — Umm al-Qura for 1366–1500 AH (1946–2077 CE) from published month lengths,
  and the arithmetical (tabular, 30-year cycle) calendar outside that span. A toggle switches
  engines and a line on screen always names the one that produced the displayed date.
  A Hijri date can differ by a day (occasionally two) from local sighting in Egypt.

Data provenance for the Umm al-Qura table: published month lengths as used by
`hijri-converter` 2.3.1 (`MONTH_STARTS`), cross-checked against official Saudi
announcements (see the anchors in `web/src/verify.mjs`) and against a second dataset
(`moment-hijri`): the two agree on 1,739 of 1,740 month starts for 1356–1500 AH.

## Build

Web (Python 3 only):

```
cd web/src && python3 build.py        # writes ../date-converter.html
```

Android (needs a JDK 17 and an Android SDK with build-tools 34 + platform 34):

```
export JAVA_HOME=/path/to/jdk17
export ANDROID_SDK_ROOT=/path/to/android-sdk
./android/build.sh out.apk
```

`build.sh` does everything by hand: aapt2 compile/link (resources, manifest, assets),
javac, d8, zip `classes.dex`, zipalign, apksigner.

## Verify

```
cd web/src && node verify.mjs
```

Covers fixed points (JDN 2451545 = 1 Jan 2000, 15 Oct 1582 = JDN 2299161, MJD 0),
Coptic anchors (1 Tout 1743 = 11 Sep 2026, 1 Tout 1740 = 12 Sep 2023, 29 Kiahk = 7 Jan,
6 Nasie of a leap year), Umm al-Qura anchors (1 Muharram 1447 = 26 Jun 2025,
1 Ramadan 1447 = 18 Feb 2026, 1 Shawwal 1446 = 30 Mar 2025, …), table integrity,
500 random round trips per direction pair, and a day-by-day sweep of 1900–2100.

## Known limitations

- On WebViews older than Chrome 57 (CSS Grid absent) the three input panels stack
  vertically instead of sitting side by side; everything works, nothing overflows.
  A `@supports not (display: grid)` flex fallback is not implemented yet.
- The shipped APK is signed with the debug key in `android/keystore/`; fine for
  side-loading, not a Play Store signing setup.
- Hijri outside 1366–1500 AH uses the arithmetical calendar and can be 1–2 days off
  Umm al-Qura or sighting.
