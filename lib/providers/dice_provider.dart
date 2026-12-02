import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/app_constants.dart';
import '../database/database_helper.dart';
import '../models/category_model.dart';
import '../models/history_model.dart';
import '../models/spot_model.dart';

class DiceProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final Random _random = Random();

  List<CategoryModel> _categories = [];
  List<SpotModel> _spots = [];
  List<HistoryModel> _historyList = [];

  String _selectedCategory = AppConstants.categoryAll;
  String _searchQuery = '';
  SpotModel? _currentWinner;
  int? _lastPickedId;
  bool _isHapticEnabled = true;
  bool _isLoading = false;

  // ==================== GETTERS ====================

  List<CategoryModel> get categories => List.unmodifiable(_categories);

  List<String> get categoryNames =>
      List.unmodifiable(_categories.map((item) => item.name));

  List<SpotModel> get spots => List.unmodifiable(_spots);

  List<HistoryModel> get historyList => List.unmodifiable(_historyList);

  String get selectedCategory => _selectedCategory;

  String get searchQuery => _searchQuery;

  SpotModel? get currentWinner => _currentWinner;

  bool get isHapticEnabled => _isHapticEnabled;

  bool get isLoading => _isLoading;

  List<SpotModel> get filteredSpots {
    if (_selectedCategory == AppConstants.categoryAll) {
      return List.unmodifiable(_spots);
    }
    return List.unmodifiable(
      _spots.where((spot) => spot.category == _selectedCategory),
    );
  }

  List<SpotModel> get searchedSpots {
    final String query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return List.unmodifiable(_spots);
    }
    return List.unmodifiable(
      _spots.where((spot) {
        final bool matchName = spot.name.toLowerCase().contains(query);
        final bool matchNotes = spot.notes.toLowerCase().contains(query);
        final bool matchCategory = spot.category.toLowerCase().contains(query);
        return matchName || matchNotes || matchCategory;
      }),
    );
  }

  int get totalHistoryCount => _historyList.length;

  String get mostFrequentSpot {
    if (_historyList.isEmpty) return '-';

    final counts = <String, int>{};
    String topSpot = _historyList.first.spotName;
    int maxCount = 0;

    for (final item in _historyList) {
      final int updatedCount = (counts[item.spotName] ?? 0) + 1;
      counts[item.spotName] = updatedCount;
      if (updatedCount > maxCount) {
        maxCount = updatedCount;
        topSpot = item.spotName;
      }
    }

    return topSpot;
  }

  // ==================== INISIALISASI DATA ====================

  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    _categories = await _dbHelper.getAllCategories();
    _spots = await _dbHelper.getAllSpots();
    _historyList = await _dbHelper.getAllHistory();

    _isLoading = false;
    notifyListeners();
  }

  // ==================== OPERASI CRUD KATEGORI ====================

  Future<String?> addCategory(String rawName) async {
    final String trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      return 'Nama kategori tidak boleh kosong.';
    }
    if (trimmed.toLowerCase() == AppConstants.categoryAll.toLowerCase()) {
      return 'Nama "${AppConstants.categoryAll}" sudah digunakan sistem.';
    }

    final bool exists = _categories.any(
      (c) => c.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) {
      return 'Kategori "$trimmed" sudah ada.';
    }

    await _dbHelper.insertCategory(CategoryModel(name: trimmed));
    _categories = await _dbHelper.getAllCategories();
    notifyListeners();
    return null;
  }

  Future<String?> updateCategory(
    CategoryModel category,
    String rawNewName,
  ) async {
    final String trimmed = rawNewName.trim();
    if (trimmed.isEmpty) {
      return 'Nama kategori tidak boleh kosong.';
    }
    if (trimmed.toLowerCase() == AppConstants.categoryAll.toLowerCase()) {
      return 'Nama "${AppConstants.categoryAll}" sudah digunakan sistem.';
    }

    final bool exists = _categories.any(
      (c) =>
          c.id != category.id && c.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) {
      return 'Kategori "$trimmed" sudah ada.';
    }

    final String oldName = category.name;
    await _dbHelper.updateCategory(
      updatedCategory: category.copyWith(name: trimmed),
      oldName: oldName,
    );

    _categories = await _dbHelper.getAllCategories();
    _spots = await _dbHelper.getAllSpots();
    _historyList = await _dbHelper.getAllHistory();

    if (_selectedCategory == oldName) {
      _selectedCategory = trimmed;
    }
    if (_currentWinner != null && _currentWinner!.category == oldName) {
      _currentWinner = _currentWinner!.copyWith(category: trimmed);
    }

    notifyListeners();
    return null;
  }

  Future<void> deleteCategory(CategoryModel category) async {
    if (category.id == null) return;
    await _dbHelper.deleteCategory(category.id!);
    _categories = await _dbHelper.getAllCategories();

    if (_selectedCategory == category.name) {
      _selectedCategory = AppConstants.categoryAll;
      _currentWinner = null;
      _lastPickedId = null;
    }
    notifyListeners();
  }

  // ==================== LOGIKA GACHA & ANTI-DUPLIKAT ====================

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _currentWinner = null;
    _lastPickedId = null;
    notifyListeners();
  }

  SpotModel? rollDice() {
    final List<SpotModel> candidates = filteredSpots;
    if (candidates.isEmpty) {
      _currentWinner = null;
      notifyListeners();
      return null;
    }

    List<SpotModel> pool = candidates;
    if (candidates.length > 1 && _lastPickedId != null) {
      final List<SpotModel> withoutLast = candidates
          .where((spot) => spot.id != _lastPickedId)
          .toList();
      if (withoutLast.isNotEmpty) {
        pool = withoutLast;
      }
    }

    final int randomIndex = _random.nextInt(pool.length);
    final SpotModel pickedSpot = pool[randomIndex];

    _currentWinner = pickedSpot;
    _lastPickedId = pickedSpot.id;
    notifyListeners();
    return pickedSpot;
  }

  void clearCurrentWinner() {
    _currentWinner = null;
    notifyListeners();
  }

  Future<void> confirmCurrentWinner() async {
    final SpotModel? winner = _currentWinner;
    if (winner == null) return;

    final HistoryModel newEntry = HistoryModel(
      spotName: winner.name,
      category: winner.category,
      pickedAt: DateTime.now(),
    );

    await _dbHelper.insertHistory(newEntry);
    _historyList = await _dbHelper.getAllHistory();
    notifyListeners();
  }

  // ==================== OPERASI CRUD TEMPAT (SPOTS) ====================

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addSpot({
    required String name,
    required String category,
    required String priceTier,
    String notes = '',
  }) async {
    final SpotModel newSpot = SpotModel(
      name: name.trim(),
      category: category,
      priceTier: priceTier,
      notes: notes.trim(),
    );

    await _dbHelper.insertSpot(newSpot);
    _spots = await _dbHelper.getAllSpots();
    notifyListeners();
  }

  Future<void> updateSpot(SpotModel updatedSpot) async {
    await _dbHelper.updateSpot(updatedSpot);
    _spots = await _dbHelper.getAllSpots();

    if (_currentWinner?.id == updatedSpot.id) {
      _currentWinner = updatedSpot;
    }
    notifyListeners();
  }

  Future<void> deleteSpot(int id) async {
    await _dbHelper.deleteSpot(id);
    _spots = await _dbHelper.getAllSpots();

    if (_currentWinner?.id == id) {
      _currentWinner = null;
    }
    if (_lastPickedId == id) {
      _lastPickedId = null;
    }
    notifyListeners();
  }

  Future<void> restoreSpot(SpotModel spot) async {
    await _dbHelper.insertSpot(spot);
    _spots = await _dbHelper.getAllSpots();
    notifyListeners();
  }

  // ==================== RIWAYAT & PENGATURAN ====================

  Future<void> clearHistory() async {
    await _dbHelper.clearAllHistory();
    _historyList = [];
    notifyListeners();
  }

  void toggleHaptic(bool isEnabled) {
    _isHapticEnabled = isEnabled;
    notifyListeners();
  }
}
