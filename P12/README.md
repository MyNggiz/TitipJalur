# Pertemuan 12 — Arsitektur Kode, Alasan Desain & Final Showcase

> **Aplikasi:** TitipJalur (`version: 1.1.0+2` di [`pubspec.yaml`](../pubspec.yaml))  
> **Repositori:** [`https://github.com/MyNggiz/TitipJalur`](https://github.com/MyNggiz/TitipJalur)  
> **Pola Arsitektur:** **Layer-First Modular Architecture + Repository Pattern (Riverpod)**  
> **Total Kode Produksi (`lib/`):** **39 file Dart** | **Analisis Statis:** `0` issues (`flutter analyze lib`) | **Pengujian:** **239/239** lulus (`23` file test)

---

## Ringkasan Pemenuhan Tugas P12

Sesuai instruksi Pertemuan 12:
1. **Struktur folder kode yang *make sense* dan mudah dipahami:** Seluruh kode di `lib/` diaudit ulang; file widget mati yang tidak terpakai (`lib/widgets/bento_icons.dart`) dihapus, uji regresi (`6.4`) di [`test/unit/p11_bugfix_regression_test.dart`](../test/unit/p11_bugfix_regression_test.dart) diperbarui ke ikon kategori Phosphor aktual pada [`ErrandCard`](../lib/widgets/errand_card.dart), dan amandemen ADR ditambahkan pada [`docs/architecture.md`](../docs/architecture.md#L400).
2. **Penjelasan arsitektur dan alasan pemilihan struktur folder:** Dijelaskan lengkap di bagian [Alasan Pemilihan Arsitektur](#3-kenapa-memilih-arsitektur-folder-seperti-ini) beserta diagram ketergantungan searah, mekanisme *Dependency Injection*, *trade-off*, serta kapan struktur ini perlu dimigrasikan ke *Feature-First*.

---

## 1. Pohon Struktur Folder Akhir (`lib/` — 39 File Dart)

Setiap folder di dalam `lib/` merepresentasikan satu lapisan tanggung jawab yang jelas:

```text
lib/
├── main.dart                                  # Bootstrap: RuntimeLog error handlers, AuthService.restoreSession(), ProviderScope
├── app.dart                                   # TitipJalurApp: Material 3 Clean Minimalist theme & initialRoute resolver
│
├── routes/                                    # [1] Routing terpusat
│   └── app_routes.dart                        # Konstanta rute & onGenerateRoute (/login, /home, /dashboard, /orders, /settings, /detail, /profile, /create)
│
├── screens/                                   # [9] Halaman utama UI (Smart Pages)
│   ├── login_screen.dart                      # Login mahasiswa (nama & NIM) + sesi tersimpan
│   ├── main_shell_screen.dart                 # Bottom navigation shell (4 tab utama)
│   ├── homepage_screen.dart                   # Ringkasan beranda, hero banner & aksi cepat
│   ├── dashboard_screen.dart                  # Feed rute terbuka, pencarian & filter jarak/kategori
│   ├── create_errand_screen.dart              # Form pembuatan pesanan baru & validasi
│   ├── detail_screen.dart                     # Detail pesanan & tombol aksi terima/selesai
│   ├── errand_orders_page.dart                # Tab Permintaan Saya & Tugas Antar (termasuk foto POD)
│   ├── profile_screen.dart                    # Pengeditan profil mahasiswa
│   └── account_settings_screen.dart           # Pengaturan akun & logout
│
├── widgets/                                   # [11] Komponen UI modular yang dapat dipakai ulang
│   ├── app_text_field.dart                    # Input field standar dengan label & borderless soft-fill
│   ├── bento_motion.dart                      # Primitive animasi (KineticTextReveal, BentoPressScale, BentoLaunchStage)
│   ├── emerald_stage_header.dart              # EmeraldStageHeader, FrostedPillButton, & grafik ActivitySparklineChart
│   ├── errand_card.dart                       # Kartu item titipan, badge status & ikon warna per kategori
│   ├── fade_slide_entry.dart                  # Animasi transisi masuk item secara bertahap
│   ├── interactive_bottom_nav.dart            # Bottom bar interaktif
│   ├── location_verification_card.dart        # LocationVerificationCard untuk verifikasi GPS ponsel ke titik antar
│   ├── primary_button.dart                    # Tombol utama standar aplikasi + loading state
│   ├── profile_form.dart                      # Form edit profil & koneksi ke profileRepositoryProvider
│   ├── responsive_container.dart              # Pembatas lebar adaptif lintas ukuran layar
│   └── state_view.dart                        # LoadingStateView, EmptyStateView, dan ErrorStateView
│
├── controllers/                               # [2] State Management (Riverpod StateNotifier)
│   ├── errand_feed_notifier.dart              # ErrandFeedNotifier (AsyncValue<List<ErrandModel>>), mutasi & reload
│   └── errand_form_notifier.dart              # ErrandFormNotifier & ErrandFormState untuk form titipan
│
├── repositories/                              # [2] Kontrak abstrak, orkestrasi data & Provider DI
│   ├── errand_repository.dart                 # ErrandRepository + ErrandRepositoryImpl + semua provider sensor/API/storage
│   └── profile_repository.dart                # ProfileRepository + ProfileRepositoryImpl + profileRepositoryProvider
│
├── models/                                    # [2] Entitas domain murni & status order
│   ├── errand_model.dart                      # ErrandModel, OrderStatus (open/accepted/completed), formatter tip & copyWith
│   └── user_model.dart                        # UserModel & serialisasi JSON profil pengguna
│
└── services/                                  # [10] Layanan teknis, integrasi sensor, penyimpanan & validator
    ├── auth_service.dart                      # Manajemen sesi Auth & persistensi SharedPreferences
    ├── errand_api_service.dart                # Client HTTP REST + ApiException
    ├── errand_local_storage_service.dart      # Persistensi JSON pesanan offline + LocalStorageException
    ├── errand_business_validator.dart         # Validasi aturan bisnis (self-errand guard, tip, status transition)
    ├── profile_validator.dart                 # Validasi nama, NIM & nomor telepon
    ├── geo_location_service.dart              # IGeoLocationService & GeoLocationService (Geolocator + Haversine)
    ├── pod_camera_service.dart                # IPodCameraService & PodCameraService (ImagePicker kamera/galeri)
    ├── app_notification_service.dart          # IAppNotificationService & AppNotificationService (local notifications)
    ├── mock_data_service.dart                 # Dataset awal & formatter mata uang Rupiah (formatRupiah)
    └── runtime_log.dart                       # RuntimeLog: diagnostic event logger non-sensitif via dart:developer
```

---

## 2. Alur Ketergantungan Searah (*Unidirectional Dependency Rule*)

```mermaid
flowchart TD
    Entry["main.dart & app.dart (Bootstrap + Theme + ProviderScope)"] --> Routes["routes/app_routes.dart"]
    Routes --> Screens["screens/ (9 Halaman)"]
    Screens --> Widgets["widgets/ (11 Komponen Reusable)"]
    Screens --> Controllers["controllers/ (ErrandFeedNotifier, ErrandFormNotifier)"]
    Controllers --> Repositories["repositories/ (ErrandRepository, ProfileRepository)"]
    Repositories --> Services["services/ (10 Layanan API, Local Storage, Validator, Sensor, Auth)"]
    Repositories --> Models["models/ (ErrandModel, UserModel)"]
    Services --> Models
    Widgets --> Models
```

Hasil verifikasi impor langsung di `lib/`:
- **`models/`** berada di dasar struktur dan tidak mengimpor `services/`, `repositories/`, `controllers/`, maupun `screens/`.
- **`services/`** hanya mengimpor `models/` (serta `mock_data_service.dart` oleh `errand_local_storage_service.dart`), tanpa pernah mengenal widget atau state controller.
- **`repositories/`** mengorkestrasi `services/` dan `models/` melalui antarmuka abstrak (`ErrandRepository`, `ProfileRepository`) dan mengekspos provider Riverpod.
- **`controllers/`** (`ErrandFeedNotifier`, `ErrandFormNotifier`) **hanya** mengimpor `repositories/` dan `models/` — terisolasi penuh dari detail implementasi `SharedPreferences`, HTTP, kamera, maupun GPS.
- **Nol *Circular Dependency***: ketergantungan mengalir satu arah dari lapisan luar (UI) menuju inti domain (`models/`).

---

## 3. Kenapa Memilih Arsitektur Folder Seperti Ini?

### A. Mengapa **Layer-First + Repository Pattern** (bukan *Flat Folder*)?
1. **Pemisahan Tanggung Jawab (*Separation of Concerns*):** Perubahan desain UI pada `screens/` atau `widgets/` (seperti redesign Clean Minimalist di P11) tidak pernah menyentuh aturan validasi bisnis (`errand_business_validator.dart`) maupun logika penyimpanan (`errand_local_storage_service.dart`).
2. **Testabilitas Tinggi melalui Abstraksi & Dependency Injection:** Kontrak abstrak pada `repositories/` (`ErrandRepository`, `ProfileRepository`) dan `services/` (`IPodCameraService`, `IGeoLocationService`, `IAppNotificationService`) memungkinkan Riverpod *provider override* di `test/` sehingga seluruh **239 unit & widget test** dapat berjalan deterministik di CI tanpa emulator Android, GPS nyata, kamera fisik, maupun server backend aktif.
3. **Orkestrasi Tunggal yang Aman:** [`ErrandRepositoryImpl`](../lib/repositories/errand_repository.dart#L32) menyatukan validasi bisnis, panggilan API, persistensi lokal dengan *rollback* saat gagal tulis, dan notifikasi lokal di satu tempat — mencegah duplikasi logika lintas halaman.

### B. Mengapa **Layer-First** (bukan *Deep Feature-First* seperti Rancangan Awal P2)?
Pada Pertemuan 2 ([`docs/architecture.md`](../docs/architecture.md#L106)), dirancang struktur *Feature-First* mendalam (`core/` + `features/{auth,errand,ai,notification}/{data,domain,presentation}/...`). Dalam perjalanan implementasi P3–P12, proyek dikonvergensikan ke **Layer-First Modular Architecture** karena empat alasan rekayasa yang terukur (*right-sizing architecture*):
1. **Skala Domain yang Kompak (~39 File, 2 Entitas Utama):** Domain TitipJalur berpusat pada dua entitas (`ErrandModel` dan `UserModel`). Memaksakan struktur *Feature-First* 4 lapis akan menghasilkan belasan folder bersarang dalam yang masing-masing hanya berisi 1–2 file (*over-engineering* & *navigation tax*).
2. **State & Komponen Bersifat Lintas Layar (*Cross-Cutting*):** `ErrandFeedNotifier`, `ErrandCard`, `StateView`, dan `ResponsiveContainer` dipakai bersama oleh `HomepageScreen`, `DashboardScreen`, `DetailScreen`, `CreateErrandScreen`, dan `ErrandOrdersPage`. Di Layer-First, komponen bersama langsung tersedia di tingkat modul tanpa kebingungan apakah ia milik `features/feed` atau `features/orders`.
3. **Kemudahan Navigasi Berbasis Peran Teknis (*Discoverability*):** Saat perbaikan bug maupun evaluasi kode:
   - Masalah tampilan → buka `screens/` atau `widgets/`
   - Masalah reaktivitas/loading/error state → buka `controllers/`
   - Masalah aturan kepemilikan, API, cache, GPS, kamera → buka `repositories/` atau `services/`
   - Masalah kontrak rute halaman → buka `routes/`
4. **Selaras dengan Ekosistem Pengujian Berbasis Lapisan:** Unit test menguji `models/` & `services/` secara murni, integration-unit test menguji `repositories/` & `controllers/`, sementara widget test menguji `screens/` & `widgets/` dengan provider override.

---

## 4. Trade-Off & Catatan Audit Transparansi

Sebagai bentuk evaluasi rekayasa yang jujur untuk presentasi P12:
1. **Batas Skala (*When to Refactor to Feature-First*):** Layer-First sangat optimal untuk aplikasi 15–50 file dengan 1–4 pengembang. Jika ke depan TitipJalur berkembang melewati >5 modul bisnis independen (misalnya Chat Realtime, Dompet/Escrow, Rating, Promo, Panel Admin) dan jumlah file di `screens/` atau `services/` melebihi ~20 file per folder, maka migrasi bertahap ke `features/<nama_fitur>/` disarankan. Karena kontrak `repositories/` dan `models/` sudah bersih, migrasi nantinya hanya bersifat pemindahan grup folder tanpa menulis ulang logika inti.
2. **Pengecualian Penamaan Legacy (`errand_orders_page.dart`):** Satu file halaman di `lib/screens/` masih menggunakan akhiran `_page.dart` (`ErrandOrdersPage`) dibanding delapan saudara lainnya (`*_screen.dart`). Nama ini sengaja dipertahankan karena dirujuk oleh beberapa berkas uji regresi P5–P11 agar kompatibilitas pengujian tetap terjaga tanpa perubahan massal yang berisiko.
3. **Akses Utilitas Ringan dari UI:** Mayoritas halaman memakai `controllers/` dan `repositories/`, namun beberapa layar masih memanggil layanan ringan secara langsung (misalnya `MockDataService.formatRupiah()` pada `detail_screen.dart`, `ProfileValidator` pada `login_screen.dart`, serta pembacaan sesi aktif `AuthService`). Untuk rilis skala lebih besar, pemindahan `formatRupiah` ke `utils/` murni dan pembungkusan sesi penuh via `AuthNotifier` dapat menjadi langkah pembersihan lanjutan.

---

## 5. Rangkuman Final Showcase (P1–P12)

| Aspek Penilaian UAS | Implementasi & Bukti Terverifikasi |
| :--- | :--- |
| **Aplikasi & Versi** | `TitipJalur` — `version: 1.1.0+2` ([`pubspec.yaml`](../pubspec.yaml)) |
| **Arsitektur Folder Akhir** | `39` file Dart dalam struktur Layer-First + Repository Pattern ([`docs/architecture.md`](../docs/architecture.md#L400)) |
| **Kontrol Versi & Branching** | `v1.0` (baseline `8d8c81c`), `v1.0_dev` (bugfix & fitur), `V1.1` (live release) |
| **Pelacakan Issue** | GitHub Issues `#1`–`#10` (`#1`–`#5` bug ditutup, `#6`–`#10` fitur/backlog) — detail di [`P11/README.md`](../P11/README.md) |
| **CI/CD Gatekeeper** | [`.github/workflows/ci_cd.yml`](../.github/workflows/ci_cd.yml): `flutter analyze lib` + `flutter test` wajib hijau sebelum `flutter build apk --release` |
| **Kualitas & Uji Otomatis** | `flutter analyze lib`: **0 issues** \| `flutter test`: **239/239 lulus** pada `23` file uji |
| **Rilis APK Android** | APK release dibangun di GitHub Actions & terpublikasi di GitHub Release `V1.1` (salinan RC sebelumnya juga terdokumentasi di [`P10/README.md`](../P10/README.md)) |
