# Water Sort 6.1 di Google Play Console

## Pendaftaran dari awal

1. Buka https://play.google.com/console/signup memakai akun Google yang akan mengelola game. Pilih akun pribadi jika menerbitkan sebagai individu atau organisasi jika mewakili badan usaha. Siapkan dokumen identitas, kontak dan profil pembayaran. Organisasi biasanya membutuhkan nomor D-U-N-S.
2. Setujui perjanjian, bayar biaya pendaftaran satu kali USD 25 di situs Google dan selesaikan verifikasi yang diminta. Untuk akun pribadi baru, ikuti juga verifikasi perangkat melalui aplikasi Play Console jika diminta. Jangan membagikan sandi, OTP atau data kartu di chat.
3. Pilih Semua aplikasi → Buat aplikasi. Isi Water Sort, bahasa Indonesia, Game, Gratis jika sesuai rencana, dan email dukungan. Periksa deklarasi sebelum menyimpan.
4. ID paket yang dipilih adalah com.games.watersort. Periksa ketersediaannya di Play Console. ID ini menghasilkan instalasi terpisah dari APK uji lama. Pastikan ID cocok dengan aplikasi Android di AdMob ketika ditautkan.

## Menyiapkan berkas

1. Pakai target API 36. Periksa dukungan ukuran halaman memori 16 KB semua pustaka native melalui pemeriksaan Play Console. Migrasikan Flutter dan alat build jika belum kompatibel.
2. Buat kunci upload sendiri di Android Studio melalui Generate Signed Bundle / APK → Android App Bundle → Create new, atau gunakan keytool milik JDK dengan perintah di bawah. Simpan berkas dan cadangan terenkripsi di luar repositori. Simpan sandi di pengelola sandi.

```powershell
keytool -genkeypair -v -keystore "$env:USERPROFILE\water-upload.jks" -storetype JKS -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

3. Isi android/key.properties secara pribadi menggunakan format berikut. Ganti nilai contoh. File ini diabaikan Git.

```properties
storeFile=C:/Users/adzan/water-upload.jks
storePassword=GANTI
keyAlias=upload
keyPassword=GANTI
```

4. Pastikan konfigurasi rilis Gradle membaca kunci upload. Untuk pengujian gunakan unit contoh Google. Uji persetujuan privasi, jaringan putus, menutup iklan sebelum selesai, bonus satu kali, kontrol suara dan tiga Hint. Periksa ukuran dan fungsi pada HP.
5. Jalankan flutter analyze dan flutter test. Buat AAB dengan flutter build appbundle --release. Hasil standar ada di build/app/outputs/bundle/release/app-release.aab. Pastikan tanda tangan benar. Jangan unggah APK uji. Naikkan angka setelah + di pubspec.yaml untuk setiap unggahan baru, termasuk jika beralih dari unit uji ke produksi.
6. Di Play Console buka Pengujian internal → Buat rilis. Ikuti Play App Signing, unggah AAB, isi catatan versi dan periksa peringatan di laporan sebelum peluncuran. Tambahkan penguji, bagikan tautan ikut serta, lalu uji instalasi dari Play.

## Halaman toko dan deklarasi

- Isi halaman toko utama dengan nama, deskripsi singkat dan lengkap, ikon PNG 512 x 512, gambar fitur 1024 x 500, serta setidaknya dua screenshot permainan yang benar-benar tersedia. Pilih kategori Teka-teki dan isi kontak.
- Sediakan kebijakan privasi publik lewat URL aktif dan tautkan di aplikasi. Jelaskan data yang diproses SDK iklan, tujuan, retensi, penghapusan dan kontak pengembang. Isi Keamanan Data sesuai versi SDK dan konfigurasi aktual.
- Dalam Konten aplikasi, deklarasikan ada iklan, penggunaan ID iklan bila berlaku, akses aplikasi, kelompok umur sebenarnya dan kuesioner rating konten. Jika menyasar anak, periksa persyaratan Keluarga sebelum tayang.
- Hilangkan klaim transaksi dan penukaran yang belum berfungsi sebelum publikasi. Jangan janjikan pencairan Coin bonus iklan.
- Di AdMob siapkan Privasi dan pesan sesuai wilayah. Tautkan aplikasi ke listing Play setelah tersedia. Cantumkan situs pengembang di listing lalu pasang app-ads.txt sesuai baris yang disediakan akun AdMob di root domain. Periksa status verifikasi dan kesiapan aplikasi.

## Menuju produksi

Akun pribadi yang dibuat setelah 13 November 2023 wajib menjalani pengujian tertutup dengan minimal 12 penguji yang tetap ikut selama 14 hari berturut-turut. Pengujian internal saja tidak memenuhi syarat itu. Kumpulkan umpan balik, perbaiki masalah, lalu ajukan akses produksi melalui Dasbor dan jawab pertanyaan pengujian dengan jujur. Setelah akses disetujui, pilih negara, buat rilis produksi, tinjau semua perubahan dan kirim untuk peninjauan. Persetujuan berada di pihak Google.

Panduan resmi tersedia di [pendaftaran](https://support.google.com/googleplay/android-developer/answer/6112435?hl=id), [pembuatan aplikasi](https://support.google.com/googleplay/android-developer/answer/9859152?hl=id), [pengujian tertutup](https://support.google.com/googleplay/android-developer/answer/14151465?hl=id) dan [penandatanganan Android](https://developer.android.com/studio/publish/app-signing).
