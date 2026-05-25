import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 8)
class ProductModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String nameAr;

  @HiveField(2)
  final String nameEn;

  @HiveField(3)
  final double basePrice;

  @HiveField(4)
  final double baseQuantity;

  @HiveField(5)
  final String baseUnit;

  @HiveField(6)
  final List<String> aliases;

  @HiveField(7)
  final String category;

  @HiveField(8)
  final String? catalogId;

  ProductModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.basePrice,
    required this.baseQuantity,
    required this.baseUnit,
    required this.aliases,
    required this.category,
    this.catalogId,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      nameAr: json['nameAr'] as String,
      nameEn: json['nameEn'] as String,
      basePrice: (json['basePrice'] as num).toDouble(),
      baseQuantity: (json['baseQuantity'] as num).toDouble(),
      baseUnit: json['baseUnit'] as String,
      aliases: List<String>.from(json['aliases'] as List),
      category: json['category'] as String? ?? 'أخرى',
      catalogId: json['catalogId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nameAr': nameAr,
      'nameEn': nameEn,
      'basePrice': basePrice,
      'baseQuantity': baseQuantity,
      'baseUnit': baseUnit,
      'aliases': aliases,
      'category': category,
      'catalogId': catalogId,
    };
  }
}
