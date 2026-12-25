#!/system/bin/sh
# Pakai: sh jalan.sh [volume_musik] [volume_mik]   (root)
# Kontrol tinymix di bawah khusus Exynos9610.
B=/data/adb/karaoke
D=/data/adb/uac2-virtual
pkill -9 mixer
if [ "$(cat /config/usb_gadget/g1/UDC)" != dummy_udc.0 ] || ! grep -q UAC2Gadget /proc/asound/cards; then
  sh $D/start.sh || exit 1
  sleep 8
fi
s(){ $B/tinymix -D 0 set "$@"; }
# mik HP (capture di card0 pcm9)
s 9 16; s 57 16; s 68 36; s 69 36; s 72 37; s 73 37
s 76 1 1; s 77 37 37; s 186 UAIF0; s 204 1; s 211 1
# earphone (playback di card0 pcm0)
s 60 12 12; s 63 174 174; s 93 0; s 141 1; s 178 SIFS0
s 308 1; s 313 1; s 357 1
exec $B/mixer "$@"
