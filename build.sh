#!/usr/bin/env bash
# Builds the offline date-converter APK without Gradle:
#   aapt2 (resources + manifest + assets) -> javac -> d8 -> zip -> zipalign -> apksigner
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/app/src/main"
BUILD="$ROOT/build"
OUT_APK="${1:-$ROOT/date-converter.apk}"

JAVA_HOME="${JAVA_HOME:-/tmp/jdk17}"
SDK="${ANDROID_SDK_ROOT:-/tmp/android-sdk}"
BT="$SDK/build-tools/34.0.0"
PLATFORM="$SDK/platforms/android-34/android.jar"
export PATH="$JAVA_HOME/bin:$PATH"

rm -rf "$BUILD"
mkdir -p "$BUILD/compiled" "$BUILD/gen" "$BUILD/classes" "$BUILD/dex"

echo "== aapt2 compile"
"$BT/aapt2" compile --dir "$SRC/res" -o "$BUILD/compiled/res.zip"

echo "== aapt2 link"
"$BT/aapt2" link \
  -o "$BUILD/base.apk" \
  -I "$PLATFORM" \
  --manifest "$SRC/AndroidManifest.xml" \
  -A "$SRC/assets" \
  --java "$BUILD/gen" \
  --min-sdk-version 21 \
  --target-sdk-version 34 \
  "$BUILD/compiled/res.zip"

echo "== javac"
javac -source 8 -target 8 -bootclasspath "$PLATFORM" -d "$BUILD/classes" \
  $(find "$BUILD/gen" "$SRC/java" -name '*.java')

echo "== d8"
"$BT/d8" --lib "$PLATFORM" --min-api 21 --output "$BUILD/dex" \
  $(find "$BUILD/classes" -name '*.class')

echo "== package classes.dex"
python3 - "$BUILD/base.apk" "$BUILD/dex/classes.dex" "$BUILD/unaligned.apk" <<'PY'
import sys, zipfile, shutil
base, dex, out = sys.argv[1], sys.argv[2], sys.argv[3]
shutil.copyfile(base, out)
with zipfile.ZipFile(out, 'a', zipfile.ZIP_DEFLATED) as z:
    z.write(dex, 'classes.dex')
print('   classes.dex added')
PY

echo "== zipalign"
"$BT/zipalign" -f -p 4 "$BUILD/unaligned.apk" "$BUILD/aligned.apk"

echo "== keystore"
if [ ! -f "$BUILD/debug.keystore" ]; then
  keytool -genkeypair -keystore "$BUILD/debug.keystore" -alias androiddebugkey \
    -storepass android -keypass android -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi

echo "== sign"
"$BT/apksigner" sign --ks "$BUILD/debug.keystore" --ks-pass pass:android \
  --key-pass pass:android --out "$OUT_APK" "$BUILD/aligned.apk"
"$BT/apksigner" verify --print-certs "$OUT_APK" | head -6
echo "== done: $OUT_APK ($(stat -c%s "$OUT_APK") bytes)"
