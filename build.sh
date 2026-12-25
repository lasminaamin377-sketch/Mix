#!/data/data/com.termux/files/usr/bin/bash
# Rakit mixer + APK di Termux (bukan sebagai root): bash build.sh
set -e
R="$(cd "$(dirname "$0")" && pwd)"
H=/data/data/com.termux/files/home
K=/data/adb/karaoke
W=$H/karaoke-app   # kunci tanda tangan APK disimpan di sini

echo "== 1. Alat"
pkg install -y git clang aapt ecj d8 apksigner
command -v keytool >/dev/null || pkg install -y openjdk-17
[ -d $H/tinyalsa ] || git clone https://github.com/tinyalsa/tinyalsa $H/tinyalsa

echo "== 2. Mixer"
mkdir -p $W/obj
T=$H/tinyalsa
clang -w -I$T/include $T/src/*.c "$R/src/mixer.c" -o $W/mixer -ldl -lpthread
clang -w -I$T/include $T/src/*.c $T/utils/tinymix.c -o $W/tinymix -ldl
su -c "pkill -9 mixer; mkdir -p $K && cp $W/mixer $W/tinymix '$R/scripts/jalan.sh' '$R/scripts/stop.sh' $K/ && chmod 755 $K/*"

echo "== 3. APK"
cd $W
JAR=$PREFIX/share/aapt/android.jar
[ -f $JAR ] || JAR=$(find $PREFIX/share -name android.jar | head -n1)
rm -rf obj/* app.apk classes.dex
ecj -source 1.7 -target 1.7 -cp $JAR -d obj "$R/app/Utama.java"
d8 --lib $JAR --min-api 26 --output . $(find obj -name '*.class')
aapt package -f -M "$R/app/AndroidManifest.xml" -I /system/framework/framework-res.apk -F app.apk
aapt add app.apk classes.dex
[ -f kunci.jks ] || keytool -genkeypair -keystore kunci.jks -storepass karaoke -keypass karaoke -alias k -keyalg RSA -keysize 2048 -validity 10000 -dname CN=karaoke
apksigner sign --ks kunci.jks --ks-pass pass:karaoke app.apk
su -c "cp $W/app.apk /sdcard/Download/KaraokeMixer.apk"
echo "SELESAI: pasang KaraokeMixer.apk dari folder Download"
