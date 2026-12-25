#!/system/bin/sh
# Pasang mixer dari hasil build Actions. Jalankan sebagai root dari folder hasil ekstrak.
cd "$(dirname "$0")" || exit 1
K=/data/adb/karaoke
pkill -9 mixer
mkdir -p $K && cp mixer tinymix jalan.sh stop.sh $K/ && chmod 755 $K/* && echo "TERPASANG, lanjut pasang KaraokeMixer.apk"
