# Iklan Android Water Sort

Aplikasi memakai SDK Google Mobile Ads Android 24.9.0 dan UMP 4.0.0 melalui GameAds.kt dan lib/android_ads.dart. Flutter tetap 3.24.5. Versi browser dan galeri tidak memuat SDK iklan.

App ID dan empat ID produksi dibaca dari admob_ids.json oleh Gradle. Secara default build Android memakai App ID aplikasi dengan empat unit contoh Google. Banner 320 x 50 hanya di menu Mulai. Interstisial dicoba saat menang jika sudah dimuat, dengan jeda 30 detik sejak penutupan terakhir. Iklan yang belum siap dilewati.

Reward Hint memberi satu langkah bantuan setelah tiga Hint gratis habis. Reward Coin memberi 150 Coin bonus setelah SDK mengonfirmasi hadiah. Saldo bonus hanya untuk membeli petunjuk saat jatah habis. Nilainya terpisah dari Store dan tidak bisa dicairkan. Kedua hadiah disimpan atau diterapkan pada perangkat. Verifikasi server belum tersedia.

Di AdMob buka Privasi dan pesan, atur pesan sesuai wilayah dan uji pilihan privasi. Aplikasi meminta pembaruan status sebelum memuat iklan. Jika izin permintaan iklan tidak tersedia, permainan tetap bisa berjalan. Atur jumlah reward pada dashboard sesuai UI. Pastikan app-ads.txt dan tautan Google Play sesuai akun.

Untuk uji gunakan flutter build apk --release. Pastikan perangkat menampilkan label iklan uji. Untuk rilis ikuti PLAY_CONSOLE.md dan siapkan kunci upload terlebih dahulu. Setelah pengujian dan pemeriksaan listing, buat AAB produksi dari PowerShell di folder proyek dengan perintah berikut.

```powershell
$env:ORG_GRADLE_PROJECT_waterLiveAds = 'true'
try {
    flutter build appbundle --release
} finally {
    Remove-Item Env:ORG_GRADLE_PROJECT_waterLiveAds
}
```

Jangan mengeklik iklan produksi sendiri. Gunakan [unit uji](https://developers.google.com/admob/android/test-ads), [panduan privasi](https://developers.google.com/admob/android/privacy), [pengungkapan data SDK](https://developers.google.com/admob/android/privacy/play-data-disclosure) dan [aturan reward](https://support.google.com/admob/answer/7313578?hl=id).
