import '../core/app_constants.dart';

class SpotModel {
  final int? id;
  final String name;
  final String category;
  final String priceTier;
  final String notes;

  const SpotModel({
    this.id,
    required this.name,
    required this.category,
    required this.priceTier,
    this.notes = '',
  });

  factory SpotModel.fromMap(Map<String, dynamic> map) {
    return SpotModel(
      id: map[AppConstants.colId] as int?,
      name: map[AppConstants.colName] as String,
      category: map[AppConstants.colCategory] as String,
      priceTier: map[AppConstants.colPriceTier] as String,
      notes: (map[AppConstants.colNotes] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) AppConstants.colId: id,
      AppConstants.colName: name,
      AppConstants.colCategory: category,
      AppConstants.colPriceTier: priceTier,
      AppConstants.colNotes: notes,
    };
  }

  SpotModel copyWith({
    int? id,
    String? name,
    String? category,
    String? priceTier,
    String? notes,
  }) {
    return SpotModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      priceTier: priceTier ?? this.priceTier,
      notes: notes ?? this.notes,
    );
  }
}
