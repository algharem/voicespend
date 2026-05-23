import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'family_member_model.g.dart';

@HiveType(typeId: 2)
class FamilyMemberModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String role;
  @HiveField(3)
  final String? avatar;
  @HiveField(4)
  final DateTime createdAt;

  FamilyMemberModel({
    required this.id,
    required this.name,
    required this.role,
    this.avatar,
    required this.createdAt,
  });

  FamilyRole get familyRole => FamilyRole.values.firstWhere(
        (e) => e.name == role,
        orElse: () => FamilyRole.guest,
      );
}
