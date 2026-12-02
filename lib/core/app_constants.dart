class AppConstants {
  AppConstants._();

  // Informasi Aplikasi
  static const String appName = 'DineDice';
  static const String appTagline = 'Local Spot Randomizer';
  static const String appVersion = '1.0.0';

  // Konfigurasi Database SQLite
  static const String dbName = 'dinedice.db';
  static const int dbVersion = 2;

  // Nama Tabel
  static const String tableCategories = 'categories';
  static const String tableSpots = 'spots';
  static const String tableHistory = 'history';

  // Kolom Umum & Tabel Categories / Spots
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colCategory = 'category';
  static const String colPriceTier = 'price_tier';
  static const String colNotes = 'notes';

  // Kolom Tabel History
  static const String colSpotName = 'spot_name';
  static const String colPickedAt = 'picked_at';

  // Label Filter Default
  static const String categoryAll = 'Semua';

  // Daftar Rentang Harga
  static const priceTiers = ['< 20rb', '20-50rb', '> 50rb'];
}
