# Water Sort untuk Android

## Menjalankan

Dari folder proyek jalankan `flutter pub get`, lalu `flutter devices` dan `flutter run -d ID_HP`. Pilih ID Samsung S7. Tekan r untuk memperbarui tampilan dan R untuk mengulang aplikasi. Perubahan Kotlin, ikon, atau berkas audio perlu build ulang.

Jalankan `flutter analyze`, `flutter test`, dan `flutter build apk --debug`. APK ada di `build/app/outputs/flutter-apk/app-debug.apk`.

## Cakupan lokal

| Kebutuhan PDF | Versi awal | Versi sekarang |
|---|---|---|
| Pembuka, menu, pilihan level | Satu level dan ikon bersudut hitam | Ilustrasi bertepi lembut, 30 tombol, kunci dan bintang |
| Aturan dan animasi | Tiga tabung tetap | 3–9 tabung, 2–7 warna, satu atau dua baris, seleksi dan tuang |
| Undo, Reset, Hint | Undo dan Reset | Konfirmasi Reset, Undo berulang, Hint mencari solusi terpendek dari posisi aktif |
| Kemenangan | Ulangi Level 1 | Lanjutkan, main lagi, pilihan level dan bintang |
| Progres | Bintang Level 1 | Bintang terbaik, jumlah kemenangan, level terakhir, urutan langkah per level, preferensi audio |
| Pengaturan | Belum ada | Musik, efek, Store, Bantuan, konfirmasi Keluar dan pratinjau iklan |
| Coin dan Store | Belum ada | Coin dan empat contoh formulir nonaktif |


## Navigasi

Tekan Mulai untuk membuka menu utama berupa kisi 30 level seperti gambar 2. Roda gigi membuka pengaturan, termasuk Store dan Bantuan. Panah biru dan tombol kembali Android dari kisi menuju pembuka. Lanjutkan muncul untuk permainan yang belum selesai.

Kado Level 30 menampilkan gembok sampai level terbuka. Aturan kunci dan hadiah penyelesaian pertama tetap sama. Pada layar permainan, ikon panah menampilkan jumlah langkah dan target. Angka tabung muncul saat memakai Hint.

## Struktur

- `lib/main.dart` mengatur layar dan interaksi. `lib/dialogs.dart` berisi panel dan contoh formulir. `lib/art.dart` menggambar langit, gelombang, tombol, kaca, air, dan kilau.
- `lib/game.dart` memvalidasi tuangan dan mencari solusi. Tabung selesai jika penuh dengan tiga lapisan sewarna. Tabung kosong diperbolehkan. Confetti dan cahaya muncul saat tabung baru selesai.
- `lib/levels.dart` menyimpan susunan dari bawah ke atas. Angka 0–6 mewakili warna, tanda | memisahkan tabung. `python tool/levels.py` menulis ulang katalog. Jangan ubah urutan level yang sudah dimainkan tanpa migrasi data.
- `lib/progress.dart` memakai SharedPreferences. Aplikasi mengulang riwayat langkah valid untuk memulihkan posisi dan Undo. Penyimpanan berlangsung setelah tiap langkah selesai. Posisi di tengah animasi kembali ke langkah terakhir yang selesai. Menghapus data aplikasi menghapus progres.
- Target tiga bintang adalah jumlah langkah minimum. Dua bintang diberikan sampai dua langkah di atas target. Selebihnya satu. Undo mengembalikan penghitung langkah. Tiga Hint berlaku bersama untuk semua level. Setelah Hint ketiga, jatah pulih dalam 10 menit. Satu iklan berhadiah yang selesai dapat memberi satu petunjuk tambahan setelah SDK dihubungkan.
- Coin dihitung dari level yang sudah dituntaskan, 5–10 per level tanpa hadiah ulang. Data lama Level 1 tetap dihitung. Angka ini untuk pengujian dan tidak dapat ditukar dengan uang.

## Aset

| Lokasi | Fungsi |
|---|---|
| `assets/design/cover.jpg` | Salinan gambar 1. Logo dan ilustrasi di atas tombol, potongan Mulai terpisah. |
| `assets/design/menu.jpg` | Gambar 2. Logo pemilihan level, gelombang, pengaturan dan kado Level 30. |
| `assets/design/play.jpg` | Gambar 3. Kembali, pengaturan, Undo, Reset, lampu Hint. |
| `assets/design/settings.jpg` | Gambar 4. Ikon audio, tombol aksi, tutup, contoh hadiah terkunci. |
| `assets/design/store.jpg` | Gambar 5. Judul, ikon tiap produk dan Coin. |
| `assets/design/products.jpg` | Gambar 6. Lencana produk, deretan operator pulsa. |
| `android/app/src/main/res/drawable-xxxhdpi/water_sort.png` | Ikon launcher asli. Format RGB tanpa alpha. |
| `android/app/src/main/res/drawable*/launch_background.xml` | Latar awal Android |
| `assets/audio/musikwatersort.mp3` | Musik berulang mulai saat menu Mulai tampil |
| `assets/audio/click.wav`, `tuang.mp3`, `win.wav` | Ketukan, air dan kemenangan |
| `assets/audio/tabungselesai.mp3` | Tabung penuh sewarna |

Potongan dibuat oleh widget Slice dalam lib/design.dart saat aplikasi berjalan. Tiap potongan memakai koordinat piksel pada salinan JPEG, tanpa pengodean ulang. Ganti koordinat bila ukuran gambar berubah. Template tabung 7 menjadi panduan CustomPainter. Versi Android 6+ memakai ilustrasi vektor water_intro.xml saat mulai, kemudian Flutter menampilkan ilustrasi pembuka setelah gambar dimuat. Android 8+ memakai ikon adaptif. Salinan pemindaian identik dengan gambar 6. Semua JPG dan PNG referensi berlatar permanen. Jangan letakkan gambar layar utuh di atas tombol. Aset desain dan audio Flutter terdaftar di pubspec.yaml. Ikon Android ada di AndroidManifest.xml.

MediaPlayer Android memutar musik pada 86% di menu, 24% saat bermain dan 10% selama efek tuang atau menang. SoundPool memainkan satu efek sekaligus. Tiga MP3 asli dipakai langsung. WAV lama untuk musik dan tuang tidak dikemas.

## Pratinjau di komputer

Klik dua kali Buka-Game.cmd lalu klik game untuk mengaktifkan musik. Progres browser terpisah dari HP. Preview.html memuat galeri dan contoh suara tanpa server.

Untuk memperbarui hasil setelah mengedit proyek, tutup tab permainan dan jalankan perintah berikut di PowerShell.

```powershell
flutter build web --release --web-renderer canvaskit --pwa-strategy=none --no-web-resources-cdn
.\Buka-Game.cmd
flutter test --dart-define=PREVIEW_FONT=C:/Windows/Fonts/arialbd.ttf
python tool/gallery.py
```

Untuk APK kecil Samsung S7 gunakan `flutter build apk --release --split-per-abi` lalu pilih app-arm64-v8a-release.apk di build/app/outputs/flutter-apk. Untuk APK universal gunakan `flutter build apk --release`. Salinan di build/ready perlu diperbarui setelah build. Kunci penandatanganan saat ini hanya untuk pengujian.

## Pemeriksaan visual

Jalankan `flutter test test/preview_test.dart --dart-define=PREVIEW_FONT=C:/Windows/Fonts/arialbd.ttf` untuk menghasilkan 18 pratinjau di `build/screens/` dengan data lokal sementara. Font uji dan bilah sistem bisa berbeda dengan HP. Folder build diabaikan oleh Git.

## Integrasi yang belum aktif

Store hanya menampilkan harga PDF dan formulir tanpa masukan pribadi. Penukaran memerlukan autentikasi, saldo server, validasi transaksi sekali saja, integrasi penyedia, panel admin serta prosedur pemrosesan dan privasi. Jangan mengonversi Coin ke saldo nyata. Tombol Tonton Iklan di Pengaturan menampilkan 150 Coin per iklan selesai. Tombol belum memutar iklan atau menambah saldo. Perlu persetujuan model hadiah oleh penyedia, ID iklan dan validasi callback sebelum kredit diberikan. Belum ada koneksi atau pengiriman data ke layanan tersebut.
