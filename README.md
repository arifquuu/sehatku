# SehatKu

**Aplikasi Pendaftaran Antrean Poliklinik & Rekam Medis Offline-First (Flutter, Android & Web)**

[![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.0-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Release](https://img.shields.io/badge/Release-v2.1.0-0B6E66?style=flat-square)](https://github.com/arifquuu/sehatku/releases/tag/v2.1.0)
[![Tests](https://img.shields.io/badge/Tests-21%2F21_Lulus-15803D?style=flat-square)](#pengujian-otomatis)
[![Platform](https://img.shields.io/badge/Platform-Android_%7C_Web-0369A1?style=flat-square)](https://github.com/arifquuu/sehatku/releases/tag/v2.1.0)

SehatKu membantu pasien klinik pratama mendaftar antrean poliklinik dari rumah, memantau jadwal praktik dokter, menyimpan catatan rekam medis lengkap secara lokal (*offline-first*), serta melakukan check-in menggunakan tiket QR antrean.

Dikembangkan oleh **Kelompok 4** pada mata kuliah **Pengembangan Aplikasi Perangkat Bergerak (A)**, Program Studi Sistem Informasi, FMIPA Universitas Tanjungpura (Semester Ganjil 2026/2027, Dosen Pengampu: Syahru Rahmayuda, S.Kom., M.Kom.).

> **Unduh rilis siap pasang (`v2.1.0`):** [Android Release APK & Flutter Web Bundle](https://github.com/arifquuu/sehatku/releases/tag/v2.1.0)

![Pratinjau Desktop SehatKu v2.1.0 dengan NavigationRail adaptif](docs/screenshots/v2/04_home_desktop_rail.png)

---

## Galeri Tampilan Aplikasi (`v2.1.0`)

Seluruh tangkapan layar berikut diambil langsung dari build **Flutter Web Release `v2.1.0`** dengan tipografi lokal **Manrope** (`400`-`800`), palet Light & Dark berkontras **WCAG AA (>= 4.5:1)**, backdrop hero editorial, dan **11 potret studio dokter lokal** (`dok-01` s.d. `dok-11`; `dok-12` dan data API memakai fallback monogram klinis per poli).

### Desktop Split View & Navigasi Adaptif (`1280x800`)

| Masuk Akun Split 2-Kolom | Beranda Desktop (`NavigationRail`) |
| :---: | :---: |
| ![Login Desktop](docs/screenshots/v2/02_login_desktop.png) | ![Beranda Desktop](docs/screenshots/v2/04_home_desktop_rail.png) |
| Panel merek editorial bertekstur kurva halus dengan highlight pill (`12 Dokter`, `QR Check-in`, `Offline SQLite`). | Navigasi otomatis beralih ke `NavigationRail` pada layar `>= 1100px`, grid dokter 3 kolom dengan efek hover. |

### Alur Mobile (`412x915`)

| Masuk Akun | Beranda Klinik | Jadwal & Filter |
| :---: | :---: | :---: |
| ![Login Mobile](docs/screenshots/v2/01_login_mobile.png) | ![Beranda Mobile](docs/screenshots/v2/03_home_mobile.png) | ![Jadwal Dokter](docs/screenshots/v2/05_jadwal_dokter.png) |
| Header merek emerald-teal kompak, atur server MySQL, dan akses demo lokal. | AppBar bersih, tiket antrean `A-012` berstatus **Aktif**, metrik terpadu, strip vital tonal, dan indikator pil aktif. | Sorting rating/tarif/pengalaman, chip `Favorit Saja`, removable active chip, dan toggle API. |

| Booking 7 Hari | Detail Rekam Medis | Tiket QR Boarding-Pass |
| :---: | :---: | :---: |
| ![Booking Detail](docs/screenshots/v2/06_booking_detail.png) | ![Rekam Medis Detail](docs/screenshots/v2/07_rekam_medis_detail.png) | ![QR Boarding Pass](docs/screenshots/v2/08_qr_boarding_pass.png) |
| Checklist persiapan kunjungan (`setState`), badge langkah bulat, quick date strip 7 hari, dan estimasi biaya. | Bottom sheet lengkap: tanda vital, keluhan, resep, catatan dokter, jadwal kontrol, dan pengingat. | Desain boarding-pass dengan side notch, garis perforasi, zona tenang putih QR, dan data pasien sinkron. |

### Kartu Pasien Digital & Mode Gelap (`412x915`)

| Profil & Mode Gelap | Ringkasan Peningkatan Visual |
| :---: | :--- |
| ![Profil Dark Mode](docs/screenshots/v2/09_profil_darkmode.png) | - **AppBar bersih:** Permukaan putih/gelap dengan garis batas tipis, menghilangkan tumpukan ganda warna teal di mobile.<br>- **Tipografi Manrope:** Font statis lokal (`400`-`800`) dengan angka tabular untuk nomor antrean, NIK, tarif, dan tanda vital.<br>- **Potret studio lokal:** 11 dokter memakai potret studio bernuansa warna poli; `dok-12` dan data API otomatis fallback ke monogram.<br>- **Navigasi konsisten:** `BottomNavigationBar` mobile memakai indikator pil aktif selaras dengan `NavigationRail` desktop.<br>- **Micro-interaction:** Hover border dan bayangan tipis pada kartu dokter Web/Desktop serta transisi halaman fade+slide `200ms`. |

---

## Masalah & Solusi

Di banyak klinik pratama, pasien masih harus datang lebih awal sekadar mengambil nomor antrean kertas, jadwal dokter mudah berubah tanpa info jelas, dan catatan resep kerap tercecer. SehatKu menyatukan seluruh alur tersebut dalam satu aplikasi:

1. **Direktori 12 Dokter lintas 6 Poliklinik** (Poli Umum, Gigi & Mulut, Anak, KIA & Kandungan, Penyakit Dalam, Mata & THT) lengkap dengan ruangan, sisa kuota harian, status BPJS, tarif konsultasi, dan opsi memuat data dokter mitra dari REST API publik.
2. **Pendaftaran Antrean & Tiket QR Cepat** dengan quick date strip 7 hari, estimasi biaya konsultasi otomatis (`Rp 0` BPJS vs tarif umum), checklist persiapan kunjungan, nomor antrean per kode poli (`A`-`F`), tiket QR siap pindai, serta pengingat notifikasi lokal.
3. **Rekam Medis Offline-First** yang menyimpan diagnosis, keluhan, tekanan darah, berat badan, resep obat, jadwal kontrol ulang, dan lampiran foto resep/hasil lab secara lokal (SQLite di Android/Desktop, fallback Hive di Web).

---

## Alur Penggunaan Aplikasi

1. **Masuk / Daftar (`/login`, `/register`):** Seluruh rute utama dilindungi `AuthGate`. Mendukung login/register akun MySQL (`bcrypt`), penghitung digit NIK langsung (`0/16`), indikator kekuatan sandi, dialog uji koneksi server, serta tombol **Masuk Mode Demo Lokal (Tanpa Server)**.
2. **Beranda (`/`):** Menampilkan kartu antrean aktif yang dapat diketuk langsung ke tiket QR, badge hijau **Aktif**, strip metrik 4 kolom terpadu di mobile, panel tonal **Tanda Vital Terakhir**, pencarian cepat, filter poli, chip `Reset`, skeleton loading, dan artikel edukasi kesehatan yang bisa dibuka di bottom sheet.
3. **Jadwal & Antrean Saya (`/jadwal`):** Tab direktori 12 dokter (ListView/GridView, sorting, `Favorit Saja`, toggle sumber REST API `DummyJSON`) dan tab riwayat antrean dengan filter status (`Semua`, `Terjadwal`, `Selesai`, `Dibatalkan`) serta tombol **QR Antrean**.
4. **Detail Dokter & Booking (`/booking`):** Menerima objek `Doctor` melalui argumen rute, menampilkan widget checklist persiapan kunjungan (`setState`), quick date strip 7 hari, pilihan sesi praktik, penjamin BPJS/Umum dengan kalkulasi biaya otomatis, dan validasi `PatientValidator`.
5. **Rekam Medis (`/rekam-medis`):** CRUD penuh ke SQLite dengan pencarian, filter poli, date picker tanggal kunjungan dan kontrol ulang, lampiran foto resep/lab (galeri/kamera + izin perangkat), serta Detail Rekam Medis Bottom Sheet.
6. **Profil & Analitik (`/profil`):** Menampilkan **Kartu Pasien Digital SehatKu**, daftar **Dokter Favorit Saya**, pengaturan Mode Gelap, pengingat kontrol H-1, uji kirim notifikasi lokal, kartu ringkas, grafik animasi **Rekap Kunjungan per Poli**, panel lipat **Status Penyimpanan & Sistem**, dan tombol keluar akun.
7. **Lab Asinkron (`/async-lab`):** Tersedia lewat Drawer (mobile) atau `NavigationRail` (desktop) untuk mengamati perbandingan eksekusi `Sync Blocking` vs `Async Sekuensial` vs `Future.wait` Paralel lengkap dengan bar perbandingan durasi dan simulasi state loading, timeout, serta offline.

---

## Fitur Utama & Stack Teknologi

| Area | Fitur | Teknologi / Paket | Berkas Utama |
| :--- | :--- | :--- | :--- |
| Desain & Tipografi | Tema Light/Dark WCAG AA, font Manrope lokal, angka tabular, hero & potret studio | Material 3, `Manrope`, `CustomPainter` | `lib/theme/sehatku_theme.dart`, `assets/fonts/`, `assets/images/`, `lib/widgets/doctor_avatar.dart` |
| Navigasi & Auth | `AuthGate`, transisi fade+slide `200ms`, `NavigationRail` desktop, pill `BottomNavigationBar` | PHP 8.3 PDO, MySQL (`bcrypt`), `http`, `SharedPreferences` | `backend/`, `lib/routing/app_router.dart`, `lib/screens/main_navigation_screen.dart`, `lib/providers/auth_provider.dart` |
| State Management | Sinkronisasi akun, tiket seed `A-012`, dokter, booking, rekam medis, tema | `provider` (`MultiProvider`, `ChangeNotifier`, `Selector`) | `lib/main.dart`, `lib/providers/clinic_data_provider.dart` |
| REST API Publik | Parsing JSON dokter mitra & artikel edukasi + reader sheet | `http`, `DummyJSON` (`/users`, `/posts`) | `lib/services/api_service.dart`, `lib/models/doctor_model.dart` |
| Offline Storage | CRUD rekam medis & booking, favorit, profil pasien, preferensi | `sqflite`, `sqflite_common_ffi`, `hive_flutter`, `shared_preferences` | `lib/services/database_helper.dart`, `lib/services/local_storage_service.dart` |
| Fitur Perangkat | Notifikasi pengingat kontrol, lampiran foto resep/lab + izin | `flutter_local_notifications`, `timezone`, `image_picker`, `permission_handler` | `lib/services/notification_service.dart`, `lib/services/media_service.dart` |
| Fitur Inovatif | Tiket QR boarding-pass (zona tenang putih di mode gelap), Kartu Pasien Digital, Mode Gelap | `qr_flutter`, `ClinicTicketCard` | `lib/screens/qr_queue_ticket_screen.dart`, `lib/widgets/ticket_clipper.dart`, `lib/screens/profile_screen.dart` |
| Pemrograman Asinkron | Lab Event Loop (sync vs async) + bar durasi & simulasi timeout/offline | Dart `Future`, `async/await`, `Future.wait`, `Completer`, `Timer` | `lib/services/async_demo_service.dart`, `tool/sync_vs_async_demo.dart` |
| Pengujian & TDD | 21 unit test, widget test, uji responsif `375px`-`1280px` Light/Dark, sinkronisasi sesi | `flutter_test`, `http/testing` (`MockClient`) | `test/widget_test.dart`, `test/arif_features_test.dart`, `test/evan_validation_tdd_test.dart`, `test/upgrade_v2_test.dart` |
| Dasar Dart & `setState` | 3 program Dart dasar & checklist persiapan kunjungan | Dart 3, `StatefulWidget` | `dart_basics/`, `lib/widgets/clinic_prep_checklist_widget.dart`, `lib/utils/patient_validator.dart` |

---

## Arsitektur Sistem & Basis Data

SehatKu memakai arsitektur dua lapis: **MySQL (`sehatku_db`)** lewat backend PHP PDO untuk autentikasi terpusat, dan **SQLite + Hive + SharedPreferences** untuk pengalaman *offline-first*.

```mermaid
flowchart LR
    UI["Flutter App (Android & Web)"]
    AUTH["AuthProvider + AuthGate"]
    CLINIC["ClinicDataProvider"]
    PHP["Backend PHP PDO (backend/)"]
    MYSQL[("MySQL (sehatku_db)")]
    SQLITE[("SQLite Lokal")]
    HIVE[("Hive & SharedPrefs")]
    PUBAPI["REST API (DummyJSON)"]

    UI --> AUTH
    UI --> CLINIC
    AUTH --> PHP
    PHP --> MYSQL
    AUTH --> HIVE
    CLINIC --> SQLITE
    CLINIC --> HIVE
    CLINIC --> PUBAPI
```

<details>
<summary>Lihat Wireframe 3 Layar Utama (SVG)</summary>

![Wireframe SehatKu](docs/wireframes/wireframe_3_layar_utama_sehatku.svg)

</details>

<details>
<summary>Lihat Diagram ERD Basis Data SehatKu (SVG)</summary>

![ERD SehatKu](docs/erd/erd_sehatku_database.svg)

</details>

---

## Endpoint Backend Autentikasi (`backend/`)

| Metode | Endpoint | Fungsi | Header / Catatan |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/health` | Status PHP dan koneksi database `sehatku_db` | Publik |
| `POST` | `/api/register` | Registrasi pasien baru (NIK 16 digit, email unik, bcrypt) | `Content-Type: application/json` |
| `POST` | `/api/login` | Verifikasi email & kata sandi, mengembalikan Bearer token + profil | `Content-Type: application/json` |
| `GET` | `/api/me` | Ambil profil pengguna aktif dari MySQL | `Authorization: Bearer <token>` |
| `POST` | `/api/logout` | Akhiri sesi autentikasi | `Authorization: Bearer <token>` |

Akun awal setelah impor `database/mysql_sehatku_schema.sql`:
- Pasien: `fadjri@sehatku.id` / kata sandi `password`
- Admin: `admin@sehatku.id` / kata sandi `password`

---

## Cara Menjalankan Lokal

### Prasyarat
- Flutter SDK (`3.50.1` / Dart `3.14.0` saat build & uji)
- PHP 8.x (`pdo_mysql`) dan MySQL (Laragon / XAMPP)
- Chrome (Web) atau emulator / perangkat Android

### Langkah

1. **Clone repository:**
   ```bash
   git clone https://github.com/arifquuu/sehatku.git
   cd sehatku
   ```
2. **Import skema MySQL `sehatku_db`:**
   ```bash
   mysql -u root < database/mysql_sehatku_schema.sql
   ```
3. **Jalankan backend PHP PDO:**
   ```bash
   php -S 0.0.0.0:8080 -t backend backend/index.php
   ```
   Default URL: `http://10.0.2.2:8080` (emulator Android) atau `http://127.0.0.1:8080` (Web/Desktop). Dapat diubah langsung dari tombol **Atur Server** pada layar Masuk.
4. **Instal paket & jalankan aplikasi:**
   ```bash
   flutter pub get
   flutter run -d chrome
   # atau di perangkat/emulator Android:
   flutter run
   ```
5. **Jalankan demo konsol sync vs async (Tugas 8):**
   ```bash
   dart run tool/sync_vs_async_demo.dart
   ```
6. **Build rilis APK & Web:**
   ```bash
   flutter build apk --release
   flutter build web --release
   ```

---

## Pengujian Otomatis

```bash
flutter analyze --no-fatal-infos
flutter test -r expanded
```

Status pada rilis `v2.1.0`:
- `flutter analyze --no-fatal-infos`: **0 error, 0 warning** (hanya info migrasi `material.dart` bawaan Flutter `3.50.1`).
- `flutter test -r expanded`: **21/21 lulus** mencakup autentikasi & `AuthGate`, Event Loop sync vs async, REST API mock, SQLite/Hive/SharedPreferences, widget `setState` & TDD Evan, detail sheet rekam medis, sorting & filter jadwal, quick date strip 7 hari, sinkronisasi nama tiket `A-012`, serta uji bebas overflow di `375px`, `390px`, `1024px`, dan `1280px` (Light & Dark).
- QA visual browser pada build Web Release `v2.1.0`: **9/9 layar lulus** tanpa overflow atau clipping.

---

## Riwayat Rilis

| Versi | Highlight | Unduhan |
| :--- | :--- | :--- |
| **`v2.1.0`** | Backdrop hero editorial, 11 potret studio dokter lokal, AppBar bersih, pill active `BottomNavigationBar`, metrik mobile terpadu, vital strip tonal, hover kartu dokter, sinkronisasi tiket `A-012`, 21/21 tes | [Release v2.1.0](https://github.com/arifquuu/sehatku/releases/tag/v2.1.0) |
| `v2.0.0` | Design system baru + font lokal Manrope, `NavigationRail` adaptif desktop, split login, quick date 7 hari, Detail Rekam Medis sheet, boarding-pass QR, Kartu Pasien Digital, bar durasi async | [Release v2.0.0](https://github.com/arifquuu/sehatku/releases/tag/v2.0.0) |
| `v1.1.0` | Integrasi penuh hasil kerja Arif, Fajri, dan Evan (`dart_basics`, `ClinicPrepChecklistWidget`, TDD validator, laporan UAS) | [Release v1.1.0](https://github.com/arifquuu/sehatku/releases/tag/v1.1.0) |
| `v1.0.0` | Rilis awal fitur utama: auth PHP + MySQL, QR antrean, notifikasi lokal, foto dokumen medis, dan Lab Asinkron | [Release v1.0.0](https://github.com/arifquuu/sehatku/releases/tag/v1.0.0) |

---

## Struktur Direktori

```text
sehatku/
├── assets/
│   ├── fonts/                   # Font statis lokal Manrope (Regular s.d. ExtraBold)
│   └── images/                  # Backdrop hero editorial & 11 potret studio dokter (doctors/)
├── backend/                     # REST API autentikasi PHP PDO + MySQL (register, login, me, logout)
├── database/                    # Skema SQL MySQL (sehatku_db) & SQLite lokal
├── docs/
│   ├── erd/                     # Diagram ERD SVG
│   ├── screenshots/             # Screenshot bukti pengujian v1 & galeri v2/
│   └── wireframes/              # Wireframe 3 layar utama SVG
├── lib/
│   ├── data/                    # Dataset lokal 12 dokter klinik lintas 6 poli & seed data
│   ├── models/                  # AppUser, Doctor, BookingAppointment, MedicalRecord, HealthArticle
│   ├── providers/               # AuthProvider & ClinicDataProvider (MultiProvider)
│   ├── routing/                 # AppRouter, named routes, transisi & AuthGate
│   ├── screens/                 # Login, Register, Home, DoctorSchedule, BookingDetail, MedicalRecord, Profile, AsyncLab, QrTicket
│   ├── services/                # ApiService, AuthService, AsyncDemoService, DatabaseHelper, LocalStorageService, NotificationService, MediaService
│   ├── theme/                   # SehatKuTheme (Light/Dark Material 3, Manrope, tabular figures)
│   ├── utils/                   # PatientValidator (validasi NIK, nama, estimasi biaya & antrean TDD)
│   ├── widgets/                 # DoctorCard, DoctorAvatar, SehatKuBrandMark, ClinicTicketCard, SkeletonBox, ClinicPrepChecklistWidget, MedicalDocumentPreview
│   └── main.dart                # Entry point MaterialApp, MultiProvider & AppRouter
├── dart_basics/                 # 3 program Dart dasar bertema SehatKu (Evan)
├── tool/                        # Skrip CLI perbandingan sinkron vs asinkron Dart Event Loop
└── test/                        # widget_test, arif_features_test, evan_validation_tdd_test, upgrade_v2_test
```

---

## Dokumentasi Pendukung

| Dokumen | Keterangan |
| :--- | :--- |
| [`docs/arsitektur_dan_setup_arif.md`](docs/arsitektur_dan_setup_arif.md) | Setup platform kerja dan struktur arsitektur teknis (Arif) |
| [`docs/dokumentasi_bagian_arif.md`](docs/dokumentasi_bagian_arif.md) | Ringkasan pengerjaan dan verifikasi jalur Lead Developer (Arif) |
| [`backend/README.md`](backend/README.md) | Panduan menjalankan backend autentikasi PHP PDO + MySQL |
| [`docs/wireframe_dan_desain_ui.md`](docs/wireframe_dan_desain_ui.md) | Wireframe 3 layar utama dan panduan desain antarmuka |
| [`docs/erd_database_sehatku.md`](docs/erd_database_sehatku.md) | Diagram ERD dan kamus data MySQL serta penyimpanan lokal |
| [`docs/dokumentasi_bagian_fajri.md`](docs/dokumentasi_bagian_fajri.md) | Ringkasan pengerjaan jalur UI/UX & Data (Fajri) |
| [`docs/analisis_flutter_sehatku.md`](docs/analisis_flutter_sehatku.md) | Analisis pemilihan Flutter & perbandingan `setState` vs `Provider` (Evan) |
| [`docs/analisis_bisnis_sehatku.md`](docs/analisis_bisnis_sehatku.md) | Analisis bisnis rekap poli (`visitCountByPoli`) & nilai fitur inovatif (Evan) |
| [`docs/tdd_dan_testing_evan.md`](docs/tdd_dan_testing_evan.md) | Dokumentasi QA, siklus TDD, bug log integrasi & rekomendasi (Evan) |
| [`docs/laporan_akhir_sehatku.md`](docs/laporan_akhir_sehatku.md) | Laporan akhir proyek UAS PBL Kelompok 4 - SehatKu (Evan) |
| [`docs/slide_presentasi_sehatku.md`](docs/slide_presentasi_sehatku.md) | Kerangka materi slide presentasi kelompok (Evan) |
| [`docs/panduan_video_demo_sehatku.md`](docs/panduan_video_demo_sehatku.md) | Naskah & alur rekam video demo aplikasi 3-5 menit (Evan) |
| [`database/mysql_sehatku_schema.sql`](database/mysql_sehatku_schema.sql) | Skema SQL MySQL (`sehatku_db`) siap impor ke phpMyAdmin |
| [`database/sqlite_local_schema.sql`](database/sqlite_local_schema.sql) | Skema SQLite lokal (`medical_records` dan `bookings`) |

---

## Anggota Kelompok 4

| No | Nama Anggota | Peran | Fokus Cakupan Tugas |
| :---: | :--- | :--- | :--- |
| 1 | **M. Arifqu Wa Liin (Arif)** | Lead Developer | Arsitektur, Routing & Auth Guard, MultiProvider, Demo Async vs Sync Event Loop, Backend Auth PHP + MySQL (bcrypt), Notifikasi Lokal & Galeri Medis, QR Antrean, Upgrade Visual `v2.0`-`v2.1`, Build APK & Web |
| 2 | **M. Fadjri Akbar (Fajri)** | UI/UX & Data Developer | Wireframe 3 Layar, Tema & Layout Responsif, List Dinamis 12 Dokter, 4+ Halaman UI, REST API JSON, SQLite/Hive/SharedPrefs, ERD DB |
| 3 | **Evan** | QA & Dokumentasi | Program Dasar Dart, Analisis Ekosistem & Bisnis, Widget `setState`, Unit/Widget Test & TDD, Laporan & Video Demo |
