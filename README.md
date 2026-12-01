# Smart Lab TIK
Pengembangan Smart Lab Berbasis Mobile dan Cloud Computing untuk Monitoring Ketersediaan Laboratorium
secara Real-Time di Gedung TIK Politeknik Negeri Lhokseumawe.

- `server/`  backend cloud: Flask + MySQL, REST + SSE, JWT, status otomatis dari jadwal/reservasi
- `app/`     aplikasi mobile Flutter

Mulai dari `server/README.md`, lalu `app/README.md`.

Arsitektur: Flutter (client) <-- HTTPS REST + SSE --> Flask (server cloud) <--> MySQL.
