#!/system/bin/sh
# Soundcard USB virtual lewat gadget g1 (cara kernel Samsung). Jalankan sebagai root.
D=/data/adb/uac2-virtual
G=/config/usb_gadget/g1
A=/sys/class/android_usb/android0
F=$G/functions/uac2.0
S=$D/g1.state

[ -d $G ] && [ -e $A/functions ] || { echo "g1 atau android0 tidak ada"; exit 1; }

load() {
  grep -q "^$1 " /proc/modules || insmod $D/$1.ko || { echo "gagal memuat $1"; dmesg | tail -n 15; exit 1; }
}
[ -f $D/u_audio.ko ] && load u_audio
load dummy_hcd
load usb_f_uac2

UDC=$(ls /sys/class/udc | grep dummy | head -n1)
[ -n "$UDC" ] || { echo "dummy_udc tidak muncul"; exit 1; }

mode=$(getprop sys.usb.config)
if [ -n "$mode" ] && [ "$mode" != none ]; then echo "$mode" > $S; fi

batal() {
  echo "$1"
  echo "== error terkait:"
  dmesg | grep -iE "usb: |needs at least|failed to start|configfs-gadget|Function stored" | tail -n 20
  sh $D/stop.sh
  exit 1
}

# minta Android melepas g1, lalu kosongkan daftar fungsi aktif
setprop sys.usb.config none
sleep 3
echo "" > $G/UDC 2>/dev/null
echo 1 > $A/enable
echo 0 > $A/enable

# pasang uac2 ke daftar tunggu (cukup sekali sejak reboot)
ada=0
for l in $G/configs/*/*; do
  [ -L "$l" ] && [ "$(basename "$(readlink "$l")")" = uac2.0 ] && ada=1
done
if [ $ada = 0 ]; then
  if [ ! -d $F ]; then
    mkdir $F || batal "gagal membuat uac2.0"
    for kv in "c_chmask 3" "p_chmask 3" "c_srate 48000" "p_srate 48000" "c_ssize 2" "p_ssize 2"; do
      set -- $kv
      echo $2 > $F/$1 || batal "gagal mengisi $1"
    done
  fi
  CFG=$(ls -d $G/configs/* | head -n1)
  ln -s $F $CFG/uac2.0 || batal "gagal memasang uac2.0"
fi

# aktifkan uac2
echo uac2_func > $A/functions || batal "gagal menulis daftar fungsi"
dmesg | tail -n 100 | grep -q "enable device\[uac2_func\]" || batal "kernel tidak mengenali nama uac2_func"

echo $UDC > $G/UDC || batal "gagal mengikat ke $UDC"
echo 1 > $A/enable || batal "gagal menyalakan g1"
sleep 2
echo "== g1 terikat ke: $(cat $G/UDC)"
cat /proc/asound/cards
