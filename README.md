# EcoPick ♻️

Aplikasi mobile berbasis Flutter untuk memudahkan pengelolaan dan penjemputan sampah terpilah langsung dari rumah, dilengkapi pemindaian jenis sampah berbasis AI dan sistem poin ramah lingkungan.

---

## Tampilan Aplikasi

| Halaman Masuk & Beranda | Pemindaian Sampah (AI Scan) | Penjemputan | Profil & Pengaturan |
| :---: | :---: | :---: | :---: |
| ![Beranda](assets/screenshots/home.jpeg) | ![AI Scan](assets/screenshots/scan.jpeg) | ![Pickup](assets/screenshots/pickup.jpeg) | ![Profil](assets/screenshots/profile.jpeg) |

---

## Fitur Utama
- **AI Scanner:** Mendeteksi jenis sampah (misalnya plastik, kertas, kaleng, kaca, kardus), kondisi kebersihan, estimasi berat, dan poin otomatis menggunakan kamera dan Google Gemini AI.
- **Autentikasi & Manajemen Profil:** Registrasi, login aman, ubah kata sandi, foto profil, serta pengelolaan alamat tersimpan menggunakan Supabase.
- **Request Pickup & Tracking:** Pemesanan penjemputan sampah terpilah dan pelacakan status penjemputan secara *real-time*.
- **Eco-Wallet & Impact Tracker:** Akumulasi poin dari setiap penyetoran sampah, serta pantauan dampak lingkungan pengguna.
- **Notifikasi, Bantuan & Riwayat:** Pusat notifikasi status penjemputan, halaman pusat bantuan, serta catatan riwayat sampah yang telah disetorkan.

---

## Teknologi yang Digunakan
- **Frontend:** Flutter & Dart
- **Backend & Database:** Supabase (PostgreSQL, Authentication, Edge Functions, Storage)
- **AI Engine:** Google Gemini (`gemini-3-flash-preview`) via Supabase Edge Function

---

## Cara Menjalankan Proyek

### 1. Prasyarat
- Flutter SDK terinstal (`flutter doctor` aman)
- Akun dan proyek Supabase yang sudah aktif

### 2. Instalasi & Konfigurasi
1. **Clone repositori ini:**
   ```bash
   git clone [https://github.com/rhuslietaj/EcoPick.git](https://github.com/rhuslietaj/EcoPick.git)
   cd EcoPick

2. **Unduh dependensi Flutter:**
   `flutter pub get`

3. **Jalankan aplikasi:**
   `flutter run`
   *(Catatan: Konfigurasi koneksi ke Supabase sudah terpasang secara default sehingga aplikasi dapat langsung dijalankan.).*

---

## Akun Demo 
Aplikasi sudah terhubung langsung ke server Supabase. Silakan jalankan `flutter run` dan masuk menggunakan akun berikut (atau daftar akun baru langsung di aplikasi):
* **Email:** `User@gmail.com`
* **Password:** `Password123!`

---

## Struktur Proyek
- `lib/screens/` — Halaman UI aplikasi:
  - `entry.dart` — Halaman login & registrasi
  - `home.dart` — Beranda, pemindaian AI, dan ringkasan poin
  - `pickup.dart` — Pemesanan & pelacakan penjemputan sampah
  - `profile_edit.dart` — Ubah profil pengguna & foto profil
  - `addresses.dart` — Daftar alamat penjemputan tersimpan
  - `change_password.dart` — Pengaturan ubah kata sandi
  - `notifications.dart` — Pusat notifikasi aktivitas
  - `help.dart` — Halaman bantuan & FAQ pengguna
- `lib/scan_service.dart` — Komunikasi ke Supabase Edge Function (AI Scan)
- `lib/supa.dart` — Inisialisasi client Supabase
- `lib/state.dart` — Manajemen state aplikasi
- `lib/avatar.dart` & `lib/characters.dart` — Komponen avatar & karakter maskot
- `lib/extras.dart` — Fitur tambahan & komponen pendukung
- `lib/main.dart` — Entry point aplikasi
- `supabase/functions/scan/` — Kode Deno Edge Function untuk Gemini AI
- `supabase/schema.sql` — Skema tabel & izin database PostgreSQL
- `env.example.json` — Templat variabel lingkungan

---

## Status Pengembangan
- [x] Desain UI dan alur utama aplikasi
- [x] Autentikasi pengguna & database PostgreSQL (Supabase)
- [x] Pemindaian sampah dengan kamera & AI via Edge Function
- [x] Impact Tracker
- [x] Fitur edit profil pengguna (data diri, alamat tersimpan, ubah kata sandi, dan foto profil)
- [x] Sistem notifikasi dan halaman bantuan
- [ ] Penukaran poin Eco-Wallet ke e-wallet
- [ ] Sinkronisasi akun Google

## Laporan dan Dokumentasi
Google Drive: https://drive.google.com/drive/folders/1z1KH2TEP_akIwczEnXsizDJLsiDWQSRu?usp=sharing

## Tim Pengembang 
- Ai Siti Qomariah (24552011276) - Frontend & UI/UX 
- Jelita Rhuslieta (24552011371) - Full-Stack Developer & UI/UX 