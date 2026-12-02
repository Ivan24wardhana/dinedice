import '../core/app_constants.dart';

class HistoryModel {
  final int? id;
  final String spotName;
  final String category;
  final DateTime pickedAt;

  const HistoryModel({
    this.id,
    required this.spotName,
    required this.category,
    required this.pickedAt,
  });

  factory HistoryModel.fromMap(Map<String, dynamic> map) {
    return HistoryModel(
      id: map[AppConstants.colId] as int?,
      spotName: map[AppConstants.colSpotName] as String,
      category: map[AppConstants.colCategory] as String,
      pickedAt: DateTime.parse(map[AppConstants.colPickedAt] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) AppConstants.colId: id,
      AppConstants.colSpotName: spotName,
      AppConstants.colCategory: category,
      AppConstants.colPickedAt: pickedAt.toIso8601String(),
    };
  }
}
