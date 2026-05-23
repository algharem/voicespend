// import 'package:equatable/equatable.dart';

// class CategoryEntity extends Equatable {
//   final String id;
//   final String name;
//   final String nameAr;
//   final String icon;
//   final int colorValue;
//   final bool isDefault;
//   final List<String> keywords;

//   const CategoryEntity({
//     required this.id,
//     required this.name,
//     required this.nameAr,
//     required this.icon,
//     required this.colorValue,
//     this.isDefault = false,
//     required this.keywords,
//   });

//   @override
//   List<Object?> get props => [id, name, nameAr, icon, colorValue, isDefault, keywords];
// }

import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final String nameAr;
  final String icon;
  final int color;
  final List<String> keywords;
  final bool isDefault;
  final double? monthlyBudget;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.icon,
    required this.color,
    required this.keywords,
    this.isDefault = false,
    this.monthlyBudget,
  });

  @override
  List<Object?> get props =>
      [id, name, nameAr, icon, color, keywords, isDefault, monthlyBudget];
}
