import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../core/app_constants.dart';
import '../models/history_model.dart';
import '../models/spot_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String fullPath = join(dbPath, AppConstants.dbName);

    return openDatabase(
      fullPath,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.tableSpots} (
        ${AppConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${AppConstants.colName} TEXT NOT NULL,
        ${AppConstants.colCategory} TEXT NOT NULL,
        ${AppConstants.colPriceTier} TEXT NOT NULL,
        ${AppConstants.colNotes} TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableHistory} (
        ${AppConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${AppConstants.colSpotName} TEXT NOT NULL,
        ${AppConstants.colCategory} TEXT NOT NULL,
        ${AppConstants.colPickedAt} TEXT NOT NULL
      )
    ''');

    await _seedInitialSpots(db);
  }

  FutureOr<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Menangani perubahan struktur tabel pada versi mendatang tanpa menghapus data pengguna.
  }

  Future<void> _seedInitialSpots(Database db) async {
    final Batch batch = db.batch();
    for (final spotData in AppConstants.initialSeedSpots) {
      batch.insert(AppConstants.tableSpots, spotData);
    }
    await batch.commit(noResult: true);
  }

  // ==================== OPERASI CRUD SPOTS ====================

  Future<int> insertSpot(SpotModel spot) async {
    final Database db = await database;
    return db.insert(
      AppConstants.tableSpots,
      spot.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SpotModel>> getAllSpots() async {
    final Database db = await database;
    final maps = await db.query(
      AppConstants.tableSpots,
      orderBy: '${AppConstants.colId} DESC',
    );
    return maps.map((map) => SpotModel.fromMap(map)).toList();
  }

  Future<int> updateSpot(SpotModel spot) async {
    final Database db = await database;
    return db.update(
      AppConstants.tableSpots,
      spot.toMap(),
      where: '${AppConstants.colId} = ?',
      whereArgs: [spot.id],
    );
  }

  Future<int> deleteSpot(int id) async {
    final Database db = await database;
    return db.delete(
      AppConstants.tableSpots,
      where: '${AppConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<void> resetToDefaultSpots() async {
    final Database db = await database;
    await db.delete(AppConstants.tableSpots);
    await _seedInitialSpots(db);
  }

  // ==================== OPERASI CRUD HISTORY ====================

  Future<int> insertHistory(HistoryModel history) async {
    final Database db = await database;
    return db.insert(AppConstants.tableHistory, history.toMap());
  }

  Future<List<HistoryModel>> getAllHistory() async {
    final Database db = await database;
    final maps = await db.query(
      AppConstants.tableHistory,
      orderBy: '${AppConstants.colId} DESC',
    );
    return maps.map((map) => HistoryModel.fromMap(map)).toList();
  }

  Future<void> clearAllHistory() async {
    final Database db = await database;
    await db.delete(AppConstants.tableHistory);
  }
}
