# Karaoke Mixer (Android, root)

Mencampur musik internal HP dan mik HP untuk streaming karaoke (misalnya TikTok),
dengan monitor di earphone kabel dan fader volume di aplikasi.

## Diuji pada
- Android 12, chipset Exynos9610, kernel 4.14, root Magisk, Termux

## Cara kerja
```
Pemutar musik -> "headset USB" virtual (dummy_hcd) -> UAC2Gadget (card 2) --+
                                                                            +-> mixer -> earphone (card0 pcm0)
Mik HP (card0 pcm9) --------------------------------------------------------+        -> mik USB -> TikTok
```

## Isi
| Folder/file | Fungsi |
|---|---|
| `src/mixer.c` | program mixer (tinyalsa), membaca volume dari `/data/adb/karaoke/vol.txt` |
| `app/` | aplikasi Android: fader, MULAI, STOP, CEK STATUS |
| `scripts/` | menyiapkan mik dan earphone, menjalankan dan menghentikan mixer |
| `uac2/` | mengaktifkan dan mematikan USB audio virtual |
| `build.sh` | merakit semuanya di Termux |

## Pasang
1. Siapkan `/data/adb/uac2-virtual/` berisi `dummy_hcd.ko`, `u_audio.ko`, `usb_f_uac2.ko`
   (harus cocok dengan kernel HP, tidak disertakan) serta `uac2/start.sh` dan `uac2/stop.sh`.
2. Matikan "Nonaktifkan perutean audio USB" di Opsi pengembang.
3. Di Termux: `bash build.sh`
4. Pasang `KaraokeMixer.apk` dari folder Download, beri izin root.

## Menyesuaikan untuk HP lain
- Nomor kartu/PCM di `src/mixer.c` (`buka(2,0..)`, `buka(0,9..)`, `buka(0,0..)`).
- Kontrol `tinymix` di `scripts/jalan.sh`. Cari dengan membandingkan
  `tinymix -D 0 contents` saat diam dan saat merekam/memutar.

## Catatan
- Kalau perutean USB tercatat nonaktif padahal sakelarnya mati, nyalakan lalu matikan lagi.
- Tekan STOP setelah selesai; mode USB dikembalikan seperti semula.

## Ide pengembangan
- Echo/reverb pada mik
- Pilihan mik mono/stereo
- Meter level di aplikasi
- Latensi monitor lebih kecil (perkecil `period_size`)

## Build lewat GitHub Actions
Jalankan workflow **Build**, unduh artifact `karaoke-mixer`, ekstrak, lalu
`su -c "sh /sdcard/Download/karaoke-mixer/install.sh"` dan pasang APK-nya.

Kunci tanda tangan dibuat baru setiap build, jadi hapus (uninstall) aplikasi lama
sebelum memasang APK dari Actions.
