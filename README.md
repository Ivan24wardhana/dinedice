# DineDice — Local Spot Randomizer

Aplikasi mobile Android berbasis **offline-first** yang dibangun menggunakan **Flutter (Material Design 3)** dan **SQLite** untuk mengatasi keraguan memilih tempat makan (*decision fatigue*) melalui pengacakan interaktif (*gamified gacha*) dari daftar lokasi yang dikurasi sendiri oleh pengguna.

---

## Fitur Utama

1. **Arena Gacha Interaktif & Filter Kategori**
   * Pengacakan tempat makan berdasarkan kategori (*Semua*, *Makan Berat*, *Kopi & Nongkrong*, *Mie / Tanggal Tua*, *Camilan*).
   * Animasi pengacakan 2 detik disertai *Haptic Feedback* fisik dan algoritma **anti-duplikat beruntun** agar hasil undian ulang tidak memunculkan tempat yang sama dua kali berturut-turut.
2. **Manajemen Tempat Makan (CRUD Offline SQLite)**
   * Tambah, ubah, dan cari tempat makan beserta estimasi harga (`< 20rb`, `20-50rb`, `> 50rb`) dan catatan menu secara *real-time*.
   * Hapus tempat dengan gestur *swipe-to-delete* dilengkapi opsi *Urungkan (Undo)*.
3. **Riwayat & Statistik Kunjungan**
   * Mencatat pilihan yang dikonfirmasi melalui tombol **Gas Ke Sini!** secara kronologis lengkap dengan metrik total kunjungan dan tempat paling sering terpilih.
4. **Pengaturan & Informasi Aplikasi**
   * Kontrol sakelar *Haptic Feedback* untuk getaran fisik saat roda pengacak berputar serta informasi versi aplikasi dan skema database SQLite lokal.

---

## Arsitektur & Teknologi

* **Bahasa Pemrograman:** Dart (SDK >= 3.x)
* **Framework UI:** Flutter (Material Design 3, skema warna *Monochromatic Royal Blue* 60/30/10)
* **Database Lokal:** SQLite (`sqflite` + `path`) dengan migrasi `onCreate` & `onUpgrade`
* **State Management:** `provider` (`ChangeNotifier`)
* **Pola Arsitektur:** Clean Architecture ringan (`core`, `models`, `database`, `providers`, `screens`, `widgets`)

```text
lib/
├── core/
│   ├── app_constants.dart      # Konstanta DB, tabel, kategori, rentang harga, & seed data awal
│   └── app_theme.dart          # Palet warna 60/30/10 & ThemeData Material 3
├── models/
│   ├── spot_model.dart         # Model data tempat makan (immutable)
│   └── history_model.dart      # Model data log riwayat (immutable)
├── database/
│   └── database_helper.dart    # Singleton SQLite, migrasi, & query CRUD
├── providers/
│   └── dice_provider.dart      # State management & algoritma pengacakan anti-duplikat
├── screens/
│   ├── main_navigation.dart    # Kerangka Bottom Navigation Bar (4 tab)
│   ├── home_screen.dart        # Tab 1: Arena Gacha
│   ├── spots_screen.dart       # Tab 2: Daftar Tempat & CRUD
│   ├── history_screen.dart     # Tab 3: Statistik & Riwayat
│   └── settings_screen.dart    # Tab 4: Pengaturan haptic & informasi aplikasi
├── widgets/
│   └── spot_form_modal.dart    # Bottom sheet form tambah & edit tempat
└── main.dart                   # Entry point aplikasi
```

---

## Cara Instalasi (Android APK)

1. Buka halaman [**GitHub Releases**](https://github.com/Ivan24wardhana/dinedice/releases).
2. Unduh file **`app-release.apk`** pada rilis terbaru (`v1.0.0`).
3. Buka file APK di perangkat Android dan izinkan instalasi dari sumber tidak dikenal (*Install from unknown sources*) jika diminta.

---

## Menjalankan dari Kode Sumber

```bash
git clone [https://github.com/Ivan24wardhana/dinedice.git](https://github.com/Ivan24wardhana/dinedice.git)
cd dinedice
flutter pub get
flutter run
```

---

## Pengembang

* **Ivan Kusuma Wardhana** — Sistem Informasi, Universitas Jenderal Achmad Yani Yogyakarta