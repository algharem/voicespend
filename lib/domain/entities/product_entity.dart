import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String nameAr;
  final String nameEn;
  final double basePrice;
  final double baseQuantity;
  final String baseUnit;
  final List<String> aliases;
  final String category;

  const ProductEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.basePrice,
    required this.baseQuantity,
    required this.baseUnit,
    required this.aliases,
    required this.category,
  });

  @override
  List<Object?> get props => [
        id,
        nameAr,
        nameEn,
        basePrice,
        baseQuantity,
        baseUnit,
        aliases,
        category,
      ];
}
