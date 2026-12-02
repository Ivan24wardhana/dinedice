import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../core/app_constants.dart';
import '../models/category_model.dart';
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
      CREATE TABLE ${AppConstants.tableCategories} (
        ${AppConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${AppConstants.colName} TEXT NOT NULL UNIQUE
      )
    ''');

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
  }

  FutureOr<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ${AppConstants.tableCategories} (
          ${AppConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
          ${AppConstants.colName} TEXT NOT NULL UNIQUE
        )
      ''');
    }
  }

  // ==================== OPERASI CRUD CATEGORIES ====================

  Future<int> insertCategory(CategoryModel category) async {
    final Database db = await database;
    return db.insert(
      AppConstants.tableCategories,
      category.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final Database db = await database;
    final maps = await db.query(
      AppConstants.tableCategories,
      orderBy: '${AppConstants.colId} ASC',
    );
    return maps.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<void> updateCategory({
    required CategoryModel updatedCategory,
    required String oldName,
  }) async {
    final Database db = await database;
    await db.transaction((txn) async {
      await txn.update(
        AppConstants.tableCategories,
        updatedCategory.toMap(),
        where: '${AppConstants.colId} = ?',
        whereArgs: [updatedCategory.id],
      );

      await txn.update(
        AppConstants.tableSpots,
        {AppConstants.colCategory: updatedCategory.name},
        where: '${AppConstants.colCategory} = ?',
        whereArgs: [oldName],
      );

      await txn.update(
        AppConstants.tableHistory,
        {AppConstants.colCategory: updatedCategory.name},
        where: '${AppConstants.colCategory} = ?',
        whereArgs: [oldName],
      );
    });
  }

  Future<int> deleteCategory(int id) async {
    final Database db = await database;
    return db.delete(
      AppConstants.tableCategories,
      where: '${AppConstants.colId} = ?',
      whereArgs: [id],
    );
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
