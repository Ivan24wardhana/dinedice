class AppConstants {
  AppConstants._();

  // Informasi Aplikasi
  static const String appName = 'DineDice';
  static const String appTagline = 'Local Spot Randomizer';
  static const String appVersion = '1.0.0';

  // Konfigurasi Database SQLite
  static const String dbName = 'dinedice.db';
  static const int dbVersion = 1;

  // Nama Tabel
  static const String tableSpots = 'spots';
  static const String tableHistory = 'history';

  // Kolom Tabel Spots
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colCategory = 'category';
  static const String colPriceTier = 'price_tier';
  static const String colNotes = 'notes';

  // Kolom Tabel History
  static const String colSpotName = 'spot_name';
  static const String colPickedAt = 'picked_at';

  // Daftar Kategori Filter
  static const String categoryAll = 'Semua';
  static const spotCategories = [
    'Makan Berat',
    'Kopi & Nongkrong',
    'Mie / Tanggal Tua',
    'Camilan',
  ];

  // Daftar Tingkat Harga
  static const priceTiers = [r'$', r'$$', r'$$$'];

  // Data Awal (Seed Data) saat database pertama kali dibuat
  static const initialSeedSpots = [
    {
      colName: 'Warung Makan Bu Ida',
      colCategory: 'Makan Berat',
      colPriceTier: r'$',
      colNotes: 'Lauk rumahan komplit, porsi mengenyangkan',
    },
    {
      colName: 'Warmindo Power Rangers',
      colCategory: 'Mie / Tanggal Tua',
      colPriceTier: r'$',
      colNotes: 'Magelangan spesial dan es teh jumbo penyelamat akhir bulan',
    },
    {
      colName: 'Toleransi Kopi Banyuraden',
      colCategory: 'Kopi & Nongkrong',
      colPriceTier: r'$$',
      colNotes: 'Suasana tenang, cocok buat nugas atau diskusi proyek',
    },
    {
      colName: 'Ayam Geprek Sambal Korek',
      colCategory: 'Makan Berat',
      colPriceTier: r'$',
      colNotes: 'Bisa ambil nasi sepuasnya, level pedas fleksibel',
    },
    {
      colName: 'Burjo Borneo 24 Jam',
      colCategory: 'Mie / Tanggal Tua',
      colPriceTier: r'$',
      colNotes: 'Buka 24 jam, andalan saat lembur ngoding malam',
    },
    {
      colName: 'Kopi Tuku & Roti Bakar',
      colCategory: 'Camilan',
      colPriceTier: r'$$',
      colNotes: 'Kopi susu gula aren dan roti bakar cokelat keju',
    },
  ];
}
