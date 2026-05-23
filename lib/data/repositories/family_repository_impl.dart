import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/app_logger.dart';
import '../../domain/entities/family_member_entity.dart';
import '../../domain/repositories/family_repository.dart';
import '../local/hive_boxes.dart';
import '../models/family_member_model.dart';

@Injectable(as: FamilyRepository)
class FamilyRepositoryImpl implements FamilyRepository {
  final Box<FamilyMemberModel> _familyBox;

  FamilyRepositoryImpl()
      : _familyBox = Hive.box<FamilyMemberModel>(HiveBoxes.familyMembers);

  @override
  Future<List<FamilyMemberEntity>> getAllMembers() async {
    try {
      return _familyBox.values.map((m) => _toEntity(m)).toList();
    } catch (e, stack) {
      AppLogger.e('Failed to get family members', e, stack);
      throw DatabaseFailure('Failed to load family members', stackTrace: stack);
    }
  }

  @override
  Future<FamilyMemberEntity?> getMemberById(String id) async {
    try {
      final model = _familyBox.get(id);
      return model != null ? _toEntity(model) : null;
    } catch (e, stack) {
      AppLogger.e('Failed to get family member', e, stack);
      throw DatabaseFailure('Failed to load family member', stackTrace: stack);
    }
  }

  @override
  Future<void> addMember(FamilyMemberEntity member) async {
    try {
      await _familyBox.put(member.id, _fromEntity(member));
    } catch (e, stack) {
      AppLogger.e('Failed to add family member', e, stack);
      throw DatabaseFailure('Failed to save family member', stackTrace: stack);
    }
  }

  @override
  Future<void> updateMember(FamilyMemberEntity member) async {
    try {
      await _familyBox.put(member.id, _fromEntity(member));
    } catch (e, stack) {
      AppLogger.e('Failed to update family member', e, stack);
      throw DatabaseFailure('Failed to update family member',
          stackTrace: stack);
    }
  }

  @override
  Future<void> deleteMember(String id) async {
    try {
      await _familyBox.delete(id);
    } catch (e, stack) {
      AppLogger.e('Failed to delete family member', e, stack);
      throw DatabaseFailure('Failed to delete family member',
          stackTrace: stack);
    }
  }

  FamilyMemberEntity _toEntity(FamilyMemberModel model) => FamilyMemberEntity(
        id: model.id,
        name: model.name,
        role: model.familyRole,
        avatar: model.avatar,
      );

  FamilyMemberModel _fromEntity(FamilyMemberEntity entity) => FamilyMemberModel(
        id: entity.id,
        name: entity.name,
        role: entity.role.name,
        avatar: entity.avatar,
        createdAt: DateTime.now(),
      );
}
