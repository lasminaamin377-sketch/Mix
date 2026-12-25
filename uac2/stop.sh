#!/system/bin/sh
# Menonaktifkan uac2, lalu Android menyusun ulang USB sendiri.
D=/data/adb/uac2-virtual
G=/config/usb_gadget/g1
A=/sys/class/android_usb/android0

mode=$(cat $D/g1.state 2>/dev/null)
[ -n "$mode" ] || mode=mtp

echo "" > $G/UDC 2>/dev/null
echo 1 > $A/enable
echo 0 > $A/enable

setprop sys.usb.config none
sleep 2
setprop sys.usb.config "$mode"
sleep 3
echo "== mode USB: $mode, g1 terikat ke: $(cat $G/UDC)"
