# Iklan Android Water Sort

Aplikasi memakai SDK Google Mobile Ads Android 24.9.0 dan UMP 4.0.0 melalui GameAds.kt dan lib/android_ads.dart. Flutter tetap 3.24.5. Versi browser dan galeri tidak memuat SDK iklan.

App ID dan empat ID produksi dibaca dari admob_ids.json oleh Gradle. Build release memakai keempat unit produksi. Debug dan profile memakai unit contoh Google. Untuk audiens campuran tanpa pemeriksaan usia, semua permintaan iklan menggunakan perlakuan anak dan batas konten G. Opsi privasi berbentuk perisai muncul jika diwajibkan UMP. Banner 320 x 50 hanya di menu Mulai. Interstisial dicoba saat menang jika sudah dimuat, dengan jeda 30 detik sejak penutupan terakhir. Iklan yang belum siap dilewati.

Reward Hint memberi satu langkah bantuan setelah tiga Hint gratis habis. Reward Coin menambah 150 Coin setelah SDK mengonfirmasi hadiah. Menu dan Store menampilkan satu saldo dari hadiah level dan iklan. Saat jatah Hint habis, pemain dapat memakai 150 Coin untuk satu Hint. Coin tidak bisa dicairkan. Kedua hadiah disimpan atau diterapkan pada perangkat. Verifikasi server belum tersedia.

Di AdMob buka Privasi dan pesan, atur pesan sesuai wilayah dan uji pilihan privasi. Aplikasi meminta pembaruan status sebelum memuat iklan. Jika izin permintaan iklan tidak tersedia, permainan tetap bisa berjalan. Atur jumlah reward pada dashboard sesuai UI. Pastikan app-ads.txt dan tautan Google Play sesuai akun.

Gunakan perangkat uji yang terdaftar di AdMob untuk menguji rilis. Jangan klik iklan asli sendiri. Untuk membuat bundle dengan unit contoh, gunakan perintah berikut.

```powershell
$env:ORG_GRADLE_PROJECT_waterLiveAds = 'false'
try {
    flutter build appbundle --release
} finally {
    Remove-Item Env:ORG_GRADLE_PROJECT_waterLiveAds
}
```
