# Smart Lab TIK - Aplikasi Flutter

Client mobile untuk monitoring ketersediaan laboratorium Gedung TIK (Politeknik Negeri Lhokseumawe).
Terhubung ke server di folder `../server` lewat REST + Server-Sent Events (real-time).

## Menjalankan
1. `flutter create .`   (membuat folder android/ios; lib/, assets/, pubspec.yaml tetap dipakai)
2. Android: buka `android/app/src/main/AndroidManifest.xml`, lalu
   - tambahkan sebelum `<application>`:  `<uses-permission android:name="android.permission.INTERNET"/>`
   - untuk uji lewat HTTP biasa, tambahkan di tag `<application ...>`:  `android:usesCleartextTraffic="true"`
     (hapus saat produksi, gunakan HTTPS)
3. `flutter pub get`
4. `dart run flutter_launcher_icons`   (opsional, ikon dari logo Polnep)
5. `flutter run`

## Alamat server
Default `http://10.0.2.2:5000` (localhost dari emulator Android).
HP asli: pakai IP laptop di jaringan yang sama, misalnya `http://192.168.1.10:5000`,
atau domain HTTPS jika sudah di-deploy. Ubah lewat tombol **Pengaturan server** di halaman login.

## Fitur
Login 3 peran, beranda real-time (SSE), detail lab + jadwal per hari, reservasi (validasi bentrok di server),
riwayat reservasi, notifikasi perubahan status, favorit, mode offline (cache data terakhir),
admin: ubah status lab (otomatis/manual) dan kelola jadwal.
