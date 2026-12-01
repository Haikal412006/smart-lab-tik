# Smart Lab TIK

**Pengembangan Smart Lab Berbasis Mobile dan Cloud Computing untuk Monitoring Ketersediaan Laboratorium secara Real-Time di Gedung TIK Politeknik Negeri Lhokseumawe.**

Smart Lab TIK merupakan aplikasi berbasis mobile yang digunakan untuk memantau ketersediaan laboratorium dan mengelola reservasi penggunaan laboratorium secara digital.

## Teknologi yang Digunakan

- **Flutter** — pengembangan aplikasi mobile.
- **Firebase Authentication** — autentikasi pengguna.
- **Cloud Firestore** — penyimpanan dan pengelolaan data secara cloud.
- **Dart** — bahasa pemrograman aplikasi.

## Arsitektur Sistem

```text
Mahasiswa / Dosen / Admin
          |
          v
     Flutter App
          |
          | Firebase Authentication
          | Cloud Firestore
          v
      Firebase Cloud
```

Aplikasi Flutter berkomunikasi langsung dengan layanan Firebase. Sistem tidak lagi menggunakan Flask dan MySQL sebagai backend runtime.

## Fitur Utama

- Login berdasarkan peran pengguna: Mahasiswa, Dosen, dan Admin.
- Melihat informasi dan ketersediaan laboratorium.
- Memantau jadwal penggunaan laboratorium.
- Mengajukan reservasi laboratorium.
- Melihat dan mengelola data reservasi.
- Pengelolaan informasi laboratorium oleh admin.

## Struktur Proyek

```text
smart_lab_tik/
├── lib/
│   ├── main.dart
│   ├── api_service.dart
│   ├── models.dart
│   └── ...
├── assets/
├── android/
├── web/
├── pubspec.yaml
└── README.md
```

## Menjalankan Aplikasi

Pastikan Flutter SDK sudah terpasang.

```bash
flutter pub get
flutter run
```

Untuk menjalankan versi web:

```bash
flutter run -d chrome
```

## Konfigurasi Firebase

Aplikasi memerlukan konfigurasi Firebase yang sesuai dengan project Firebase Smart Lab TIK.

Pastikan Firebase Authentication dan Cloud Firestore sudah dikonfigurasi sebelum menjalankan aplikasi.

## Catatan Arsitektur

- Firebase Authentication digunakan untuk autentikasi pengguna.
- Cloud Firestore digunakan untuk menyimpan data pengguna, laboratorium, jadwal, dan reservasi.
- Aplikasi mengakses Firebase secara langsung.
- Tidak diperlukan server Flask atau database MySQL untuk menjalankan aplikasi saat ini.
- Akses data tetap harus dilindungi menggunakan Firestore Security Rules.

## Pengembang

Proyek Smart Lab TIK  
Program Studi Teknologi Rekayasa Komputer Jaringan  
Politeknik Negeri Lhokseumawe
