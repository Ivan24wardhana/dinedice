import '../core/app_constants.dart';

class CategoryModel {
  final int? id;
  final String name;

  const CategoryModel({this.id, required this.name});

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map[AppConstants.colId] as int?,
      name: map[AppConstants.colName] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {if (id != null) AppConstants.colId: id, AppConstants.colName: name};
  }

  CategoryModel copyWith({int? id, String? name}) {
    return CategoryModel(id: id ?? this.id, name: name ?? this.name);
  }
}
