import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';

class FamilyMemberEntity extends Equatable {
  final String id;
  final String name;
  final FamilyRole role;
  final String? avatar;

  const FamilyMemberEntity({
    required this.id,
    required this.name,
    required this.role,
    this.avatar,
  });

  @override
  List<Object?> get props => [id, name, role, avatar];
}
