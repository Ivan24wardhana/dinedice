# Product Requirements Document (PRD): DineDice

## 1. Identitas Proyek & Arsitektur Teknis
* **Nama Aplikasi:** DineDice (Local Spot Randomizer)
* **Deskripsi Produk:** Aplikasi mobile Android berbasis *offline-first* untuk mengatasi keraguan memilih tempat makan (*decision fatigue*) melalui pengacakan interaktif (*gamified gacha*) dari daftar lokasi yang dikurasi sendiri oleh pengguna.
* **Direktori Proyek Lokal:** `D:\Project Biliioner\dinedice` (Folder induk proyek: `dinedice`)
* **Repositori GitHub:** `https://github.com/Ivan24wardhana/dinedice`
* **Perangkat Uji Fisik:** Vivo T1 (Model `V2157` / Android 14 via kabel USB)
* **Jalur Distribusi:** 100% Gratis melalui **GitHub Releases** (`app-release.apk`)

| Lapisan Arsitektur | Teknologi | Peran dalam Sistem |
| :--- | :--- | :--- |
| **Bahasa Pemrograman** | Dart (SDK >= 3.x) | Logika bisnis, algoritma `Random()`, *query* database, dan deklarasi UI. |
| **Framework & UI** | Flutter (Material Design 3) | Rendering antarmuka *native* menggunakan widget Dart (tanpa CSS/HTML). |
| **Database Lokal** | SQLite (`sqflite` + `path`) | Penyimpanan relasional permanen di memori internal perangkat. |
| **State Management** | `provider` | Penghubung reaktif antara lapisan database SQLite dan komponen UI. |
| **Version Control & Rilis** | Git & GitHub Releases | Pelacakan kode per fase dan distribusi file instalasi `.apk` gratis. |

---

## 2. Standar Clean Code & Quality Gate Wajib

Seluruh penulisan kode wajib mematuhi prinsip **Clean Code** berikut agar mudah dipelihara, bebas dari *dead code*, dan lolos pengujian statis:
1. **Single Responsibility Principle (SRP):** Setiap file hanya memegang satu tanggung jawab spesifik. Widget UI dilarang menulis *query* SQL secara langsung; seluruh akses database wajib melewati `DatabaseHelper` dan dikelola oleh `DiceProvider`.
2. **Zero Magic Strings & Numbers:** Seluruh nama tabel, kolom database, daftar kategori, daftar rentang harga (`< 20rb`, `20-50rb`, `> 50rb`), dan kode warna disimpan terpusat di dalam folder `lib/core/`.
3. **Strict Typing & Immutability:** Seluruh properti pada class model (`SpotModel`, `HistoryModel`) menggunakan `final`, tipe data eksplisit, serta metode konversi `toMap()` dan `fromMap()`.
4. **Zero Unused Imports & Files:** Tidak boleh ada satu pun file, folder, variabel, metode, atau *import* yang menganggur.

### Quality Gate Sebelum `git push` (Wajib di Setiap Fase)
Sebelum melakukan *commit* dan *push* ke GitHub pada akhir setiap fase, jalankan perintah verifikasi berikut di terminal VS Code hingga **0 error dan 0 warning**:
```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
```
> **Catatan:** Jika `dart format` melaporkan ketidaksesuaian spasi/indentasi, jalankan `dart format .` terlebih dahulu, ulangi `flutter analyze`, baru lakukan `git push`.

---

## 3. Sistem Desain UI/UX (Aturan Warna 60/30/10)

Antarmuka menggunakan skema **Monochromatic Royal Blue** dengan warna dasar biru solid tanpa gradient untuk elemen struktural, dipadukan dengan permainan tingkat *opacity* agar tampilan konsisten dan bersih.

* **60% — Warna Dominan (Latar Belakang & Permukaan):**
  * **Cool Surface White (`#F8FAFC`):** Latar belakang utama seluruh halaman.
  * **Pure White (`#FFFFFF`):** Permukaan kartu tempat makan, *Bottom Navigation Bar*, dan *modal bottom sheet*.
* **30% — Warna Sekunder (Struktur, Teks & Variasi Opacity Biru):**
  * **Deep Navy (`#0F172A`):** Teks judul utama dan ikon aktif dengan kontras tinggi.
  * **Muted Slate (`#64748B`):** Teks subjudul, catatan menu, dan label ikon non-aktif.
  * **Primary Blue Solid (`#1D4ED8`):** Warna solid tanpa gradient untuk *AppBar* dan ikon tab terpilih.
  * **Blue Opacity 8% (`#1D4ED8` alpha `0.08`):** Latar indikator pil pada *Bottom Navigation Bar*, latar `ChoiceChip` non-aktif, dan *badge* estimasi harga.
  * **Blue Opacity 18% (`#1D4ED8` alpha `0.18`):** Garis tepi (*border*) tipis pada kartu daftar tempat dan kolom pencarian.
* **10% — Warna Aksen (Titik Fokus & Interaksi):**
  * **Action Blue Solid (`#1D4ED8`):** Tombol utama **"ACAK TEMPAT!"** dan `FloatingActionButton` tambah data.
  * **Winner Highlight Card:** Satu-satunya komponen yang memakai gradient linear halus dari `#1D4ED8` ke `#2563EB` saat hasil undian pemenang ditampilkan.

---

## 4. Arsitektur Navigasi (Bottom Navigation Bar) & Konten Per Menu

Aplikasi menggunakan komponen **`NavigationBar` (Material 3)** di bagian bawah layar dengan **4 tab utama** yang terhubung langsung ke 4 layar di folder `lib/screens/`:

| Tab | Label & Ikon | Layar (`Screen`) | Rincian Isi Konten & Fitur Layar |
| :--- | :--- | :--- | :--- |
| **Tab 1** | **Gacha**<br>(`Icons.casino_rounded`) | `home_screen.dart` | • **Filter Kategori:** Deretan horizontal `ChoiceChip` (*Semua, Makan Berat, Kopi & Nongkrong, Mie / Tanggal Tua, Camilan*).<br>• **Arena Pengacak:** Kartu utama di tengah layar dengan 3 status: *Idle* (siap acak), *Spinning* (animasi teks berputar cepat 2 detik + getaran `HapticFeedback`), dan *Winner* (kartu biru gradient menampilkan nama tempat, kategori, rentang harga, dan catatan menu).<br>• **Tombol Aksi:** Tombol biru solid **"ACAK TEMPAT!"**, serta tombol **"Acak Ulang"** dan **"Gas Ke Sini!"** (menyimpan pilihan ke tab Riwayat). |
| **Tab 2** | **Tempat**<br>(`Icons.storefront_rounded`) | `spots_screen.dart` | • **Search Bar:** Kolom pencarian nama tempat atau menu secara *real-time*.<br>• **Daftar Kurasi (`ListView.separated`):** Kartu putih ber-border biru *opacity* 18% yang memuat ikon kategori, nama tempat, rentang harga (`< 20rb`, `20-50rb`, `> 50rb`), dan catatan singkat.<br>• **Aksi CRUD:** Tombol `+` (`FloatingActionButton`) memunculkan `spot_form_modal.dart` untuk tambah data; ketuk kartu untuk edit data; geser kartu ke kiri (`Dismissible`) untuk hapus data disertai tombol *Urungkan (Undo)*. |
| **Tab 3** | **Riwayat**<br>(`Icons.history_rounded`) | `history_screen.dart` | • **Kartu Statistik:** Menampilkan metrik jumlah total pengacakan dan nama tempat yang paling sering terpilih.<br>• **Log Kronologis:** Daftar urutan tempat yang dikonfirmasi melalui tombol *"Gas Ke Sini!"* beserta waktu pemilihan.<br>• **Tombol Reset Log:** Ikon hapus di *AppBar* dengan dialog konfirmasi untuk membersihkan seluruh riwayat. |
| **Tab 4** | **Pengaturan**<br>(`Icons.tune_rounded`) | `settings_screen.dart` | • **Sakelar Haptic Feedback:** Mengaktifkan atau mematikan getaran fisik saat animasi pengacakan berjalan.<br>• **Informasi Aplikasi:** Menampilkan nama aplikasi, versi rilis aplikasi (`v1.0.0`), versi skema database SQLite (`dinedice.db` Schema v1), dan identitas pengembang. |

---

## 5. Skema Database SQLite & Migrasi Lokal

Database disimpan secara lokal di memori internal perangkat Vivo T1 dengan nama `dinedice.db` (`version: 1`).

1. **Tabel `spots`:**
   * `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   * `name` (`TEXT NOT NULL`)
   * `category` (`TEXT NOT NULL`)
   * `price_tier` (`TEXT NOT NULL`) — bernilai `< 20rb`, `20-50rb`, atau `> 50rb`
   * `notes` (`TEXT`)
2. **Tabel `history`:**
   * `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   * `spot_name` (`TEXT NOT NULL`)
   * `category` (`TEXT NOT NULL`)
   * `picked_at` (`TEXT NOT NULL`)

**Strategi Migrasi & Keamanan Data:**
* **`onCreate`:** Mengeksekusi `CREATE TABLE` untuk `spots` dan `history` saat aplikasi pertama kali dijalankan, diikuti *batch insert* 6 data awal (*seed data*) dari `app_constants.dart` agar aplikasi langsung siap digunakan.
* **`onUpgrade`:** Menangani perubahan struktur tabel berbasis nomor versi (`oldVersion < newVersion`) menggunakan perintah `ALTER TABLE` tanpa menghapus data pengguna yang sudah tersimpan.
* **Proteksi Data Kurasi:** Tidak tersedia tombol penghapusan massal (*reset*) pada tabel `spots` sehingga seluruh tempat yang telah ditambahkan pengguna tersimpan permanen.

---

## 6. Struktur Folder & Matriks Keterpakaian File (Zero Dead-File)

Seluruh kode sumber berada di `D:\Project Biliioner\dinedice\lib\`. Setiap folder dan file di bawah ini dijamin terhubung dan dipakai aktif hingga proses *build* rilis akhir:

```text
D:\Project Biliioner\dinedice\
├── lib/
│   ├── core/
│   │   ├── app_theme.dart          # Palet warna 60/30/10 & ThemeData Material 3
│   │   └── app_constants.dart      # Nama DB, tabel, kategori, rentang harga, & seed data awal
│   ├── models/
│   │   ├── spot_model.dart         # Struktur data Spot & serialisasi SQLite
│   │   └── history_model.dart      # Struktur data Riwayat & serialisasi SQLite
│   ├── database/
│   │   └── database_helper.dart    # Singleton sqflite, migrasi onCreate/onUpgrade, query CRUD
│   ├── providers/
│   │   └── dice_provider.dart      # State management: CRUD, filter, Random(), anti-duplikat
│   ├── screens/
│   │   ├── main_navigation.dart    # Kerangka utama dengan Bottom Navigation Bar (4 tab)
│   │   ├── home_screen.dart        # Tab 1: Arena Gacha & animasi pengacak
│   │   ├── spots_screen.dart       # Tab 2: Daftar tempat, pencarian & hapus data
│   │   ├── history_screen.dart     # Tab 3: Statistik & riwayat pilihan
│   │   └── settings_screen.dart    # Tab 4: Pengaturan haptic & informasi aplikasi
│   ├── widgets/
│   │   └── spot_form_modal.dart    # Bottom sheet form untuk tambah & edit Spot
│   └── main.dart                   # Entry point aplikasi & injeksi ChangeNotifierProvider
├── pubspec.yaml                    # Konfigurasi package (sqflite, path, provider, material_ui)
└── README.md                       # Dokumentasi teknis & tautan unduhan APK
```

### Matriks Keterpakaian File (Traceability Matrix)

| File | Di-import & Dipakai Oleh | Bukti Keterpakaian di Produksi |
| :--- | :--- | :--- |
| `main.dart` | Flutter Engine (Entry Point) | Menginisialisasi `ChangeNotifierProvider` (`DiceProvider`) dan memuat `AppTheme` serta `MainNavigation`. |
| `core/app_theme.dart` | `main.dart`, `home_screen.dart`, `spots_screen.dart`, `history_screen.dart`, `settings_screen.dart`, `spot_form_modal.dart` | Menyediakan konstanta warna biru solid `#1D4ED8`, variasi *opacity*, dan tema global Material 3. |
| `core/app_constants.dart` | `main.dart`, `database_helper.dart`, `dice_provider.dart`, `home_screen.dart`, `settings_screen.dart`, `spot_form_modal.dart` | Menyediakan nama tabel SQLite, daftar kategori filter, rentang harga (`< 20rb`, `20-50rb`, `> 50rb`), dan 6 data *seed* bawaan. |
| `models/spot_model.dart` | `database_helper.dart`, `dice_provider.dart`, `home_screen.dart`, `spots_screen.dart`, `spot_form_modal.dart` | Menjadi tipe data utama objek tempat makan di seluruh lapisan database dan UI. |
| `models/history_model.dart` | `database_helper.dart`, `dice_provider.dart`, `history_screen.dart` | Menjadi tipe data log riwayat saat tombol *"Gas Ke Sini!"* ditekan dan ditampilkan di Tab 3. |
| `database/database_helper.dart` | `dice_provider.dart` | Menjalankan seluruh operasi SQLite (`insert`, `query`, `update`, `delete`, dan *initial seeding* saat `onCreate`). |
| `providers/dice_provider.dart` | `main.dart`, semua file di `screens/`, `spot_form_modal.dart` | Mengelola seluruh *state* aplikasi, logika pengacakan anti-duplikat, dan status *haptic*. |
| `screens/main_navigation.dart` | `main.dart` | Merender `NavigationBar` di bagian bawah layar dan mengatur perpindahan antar 4 halaman tab. |
| `screens/home_screen.dart` | `main_navigation.dart` | Dirender sebagai indeks ke-0 pada *Bottom Navigation Bar*. |
| `screens/spots_screen.dart` | `main_navigation.dart` | Dirender sebagai indeks ke-1 pada *Bottom Navigation Bar*. |
| `screens/history_screen.dart` | `main_navigation.dart` | Dirender sebagai indeks ke-2 pada *Bottom Navigation Bar*. |
| `screens/settings_screen.dart` | `main_navigation.dart` | Dirender sebagai indeks ke-3 pada *Bottom Navigation Bar* (sakelar *haptic* dan info aplikasi). |
| `widgets/spot_form_modal.dart` | `spots_screen.dart` | Dipanggil melalui `showModalBottomSheet` saat tombol `+` atau kartu tempat diketuk. |

---

## 7. Rincian Fase Pengerjaan (Fase 1 – Fase 6)

Setiap fase wajib diselesaikan secara berurutan, diuji menggunakan **Quality Gate Clean Code**, lalu di-*push* ke repositori GitHub `https://github.com/Ivan24wardhana/dinedice`.

### Fase 1: Inisialisasi Proyek, Struktur Folder & Koneksi GitHub
* **Langkah Pengerjaan:**
  1. Buka terminal dan masuk ke direktori induk, lalu buat proyek Flutter bernama `dinedice`:
     ```bash
     cd "D:\Project Biliioner"
     flutter create --org com.ivankusuma dinedice
     cd dinedice
     ```
  2. Hapus file tes bawaan yang tidak terpakai (`test/widget_test.dart`) atau sesuaikan agar tidak gagal saat `flutter analyze`.
  3. Tambahkan *dependencies* wajib pada `pubspec.yaml`:
     ```bash
     flutter pub add sqflite path provider material_ui
     ```
  4. Buat seluruh struktur folder di dalam `lib/` (`core`, `models`, `database`, `providers`, `screens`, `widgets`) serta buat file `lib/core/app_constants.dart` dan `lib/core/app_theme.dart`.
* **Quality Gate & Push GitHub:**
  ```bash
  dart format .
  flutter analyze
  git init
  git branch -M main
  git remote add origin [https://github.com/Ivan24wardhana/dinedice.git](https://github.com/Ivan24wardhana/dinedice.git)
  git add .
  git commit -m "chore(phase-1): initialize project structure, theme, constants, and dependencies"
  git push -u origin main
  ```

### Fase 2: Konfigurasi Perangkat Fisik Vivo T1 & Lapisan Model + Database SQLite
* **Langkah Pengerjaan:**
  1. Aktifkan **Developer Options** pada Vivo T1 (ketuk *Build Number* 7 kali), lalu nyalakan **USB Debugging** dan **Install via USB**. Hubungkan Vivo T1 ke laptop via USB dan pastikan terdeteksi lewat perintah `flutter devices`.
  2. Buat `lib/models/spot_model.dart` dan `lib/models/history_model.dart` dengan prinsip *immutability* (`final` fields, `fromMap`, `toMap`, `copyWith`).
  3. Buat `lib/database/database_helper.dart` dengan pola *Singleton*, implementasi migrasi `onCreate` (membuat tabel `spots` & `history` + menyuntikkan 6 *seed data* dari `app_constants.dart`), `onUpgrade`, serta metode CRUD (`insert`, `getAll`, `update`, `delete`).
* **Quality Gate & Push GitHub:**
  ```bash
  dart format .
  flutter analyze
  git add .
  git commit -m "feat(phase-2): implement immutable models and sqlite database helper with migrations"
  git push origin main
  ```

### Fase 3: Pembangunan State Management (`DiceProvider`)
* **Langkah Pengerjaan:**
  1. Buat `lib/providers/dice_provider.dart` yang mewarisi `ChangeNotifier`.
  2. Implementasikan fungsi pemuatan data awal (`loadInitialData()`), penambahan/pengubahan/penghapusan `SpotModel`, serta pencatatan dan pembersihan `HistoryModel`.
  3. Implementasikan algoritma pengacakan `rollDice()` menggunakan `Random().nextInt()` dari `dart:math` dengan logika **anti-duplikat beruntun** (menyimpan `lastPickedId` agar undian ulang tidak memunculkan tempat yang sama dua kali berturut-turut jika opsi tersedia > 1).
* **Quality Gate & Push GitHub:**
  ```bash
  dart format .
  flutter analyze
  git add .
  git commit -m "feat(phase-3): implement DiceProvider state management and anti-duplicate randomizer"
  git push origin main
  ```

### Fase 4: Pembangunan Antarmuka (Bottom Navigation Bar & 4 Layar Utama)
* **Langkah Pengerjaan:**
  1. Buat `lib/screens/main_navigation.dart` menggunakan `Scaffold` dengan `NavigationBar` (4 tab: *Gacha*, *Tempat*, *Riwayat*, *Pengaturan*) menerapkan palet biru 60/30/10.
  2. Buat `lib/widgets/spot_form_modal.dart` untuk menangani input tempat baru maupun pembaruan data tempat dengan pilihan kategori dan rentang harga (`< 20rb`, `20-50rb`, `> 50rb`).
  3. Buat empat layar utama:
     * `lib/screens/home_screen.dart` (dilengkapi animasi `Timer.periodic` 2 detik dan `HapticFeedback`).
     * `lib/screens/spots_screen.dart` (dilengkapi fitur pencarian dan `Dismissible` swipe-to-delete).
     * `lib/screens/history_screen.dart` (dilengkapi kartu statistik dan daftar kronologis).
     * `lib/screens/settings_screen.dart` (dilengkapi *switch haptic* dan informasi aplikasi).
  4. Perbarui `lib/main.dart` untuk menyatukan `ChangeNotifierProvider`, `AppTheme`, dan `MainNavigation`.
* **Quality Gate & Push GitHub:**
  ```bash
  dart format .
  flutter analyze
  git add .
  git commit -m "feat(phase-4): build Material 3 UI, bottom navigation bar, and all feature screens"
  git push origin main
  ```

### Fase 5: Pengujian Integrasi End-to-End di Perangkat Vivo T1
* **Langkah Pengerjaan:**
  1. Jalankan aplikasi langsung pada HP Vivo T1 melalui terminal VS Code:
     ```bash
     flutter run -d 3465438814000GP
     ```
  2. Verifikasi secara langsung seluruh alur berikut di perangkat Vivo T1:
     * *Seed data* otomatis muncul saat aplikasi pertama kali terbuka dan file `dinedice.db` terbentuk di memori internal.
     * Filter kategori bekerja akurat saat mengacak tempat.
     * Menambah, mengedit, dan menghapus tempat tersimpan permanen di SQLite meskipun aplikasi ditutup paksa (*force close*) dan dibuka kembali.
     * Tombol *"Gas Ke Sini!"* memperbarui statistik dan daftar di tab *Riwayat*.
     * Pastikan tidak ada satu pun file yang tidak terpakai di folder `lib/`.
  3. Perbarui file `README.md` dengan deskripsi aplikasi, fitur utama, dan panduan instalasi.
* **Quality Gate & Push GitHub:**
  ```bash
  dart format --output=none --set-exit-if-changed .
  flutter analyze
  git add .
  git commit -m "test(phase-5): verify end-to-end persistence on Vivo T1 and update documentation"
  git push origin main
  ```

### Fase 6: Build Production & Distribusi Gratis via GitHub Releases
* **Langkah Pengerjaan:**
  1. Buka `android/app/src/main/AndroidManifest.xml` dan pastikan label nama aplikasi tertulis rapi: `android:label="DineDice"`.
  2. Kompilasi aplikasi menjadi file instalasi Android rilis (`APK`) yang telah dioptimasi ukurannya:
     ```bash
     flutter build apk --release
     ```
  3. Verifikasi file hasil kompilasi berada di `D:\Project Biliioner\dinedice\build\app\outputs\flutter-apk\app-release.apk` dan uji instalasi file APK rilis tersebut di Vivo T1.
  4. Jalankan pengecekan *clean code* terakhir dan *push* tag rilis ke GitHub:
     ```bash
     dart format --output=none --set-exit-if-changed .
     flutter analyze
     git add .
     git commit -m "release(phase-6): prepare v1.0.0 production release build"
     git push origin main
     git tag -a v1.0.0 -m "Release DineDice v1.0.0"
     git push origin v1.0.0
     ```
  5. Buka halaman repositori `https://github.com/Ivan24wardhana/dinedice` di browser > klik menu **Releases** > **Draft a new release** > pilih tag `v1.0.0` > unggah file `app-release.apk` > klik **Publish release**. Tautan rilis tersebut kini dapat dibagikan dan diunduh secara gratis oleh dosen maupun pengguna lain.