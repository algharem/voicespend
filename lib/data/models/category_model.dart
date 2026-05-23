import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String nameAr;
  @HiveField(3)
  final String icon;
  @HiveField(4)
  final int colorValue;
  @HiveField(5)
  final bool isDefault;
  @HiveField(6)
  final List<String> keywords;
  @HiveField(7)
  final DateTime createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.icon,
    required this.colorValue,
    this.isDefault = false,
    required this.keywords,
    required this.createdAt,
  });

  factory CategoryModel.fromDefault(Map<String, dynamic> data) => CategoryModel(
        id: data['id'] as String,
        name: data['name'] as String,
        nameAr: data['nameAr'] as String,
        icon: data['icon'] as String,
        colorValue: data['color'] as int,
        isDefault: data['isDefault'] as bool? ?? true,
        keywords: List<String>.from(data['keywords'] as List),
        createdAt: DateTime.now(),
      );
}
