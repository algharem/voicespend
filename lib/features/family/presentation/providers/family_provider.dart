import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicespend/data/repositories/family_repository_impl.dart';
import '../../../../domain/entities/family_member_entity.dart';
import '../../../../domain/repositories/family_repository.dart';
// import '../../../data/repositories/family_repository_impl.dart';

final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  return FamilyRepositoryImpl();
});

final familyMembersProvider =
    FutureProvider<List<FamilyMemberEntity>>((ref) async {
  final repo = ref.watch(familyRepositoryProvider);
  return await repo.getAllMembers();
});

final familyActionsProvider = Provider<FamilyActions>((ref) {
  final repo = ref.watch(familyRepositoryProvider);
  return FamilyActions(repository: repo, ref: ref);
});

class FamilyActions {
  final FamilyRepository _repository;
  final Ref _ref;

  FamilyActions({required FamilyRepository repository, required Ref ref})
      : _repository = repository,
        _ref = ref;

  Future<void> addMember(FamilyMemberEntity member) async {
    await _repository.addMember(member);
    _ref.invalidate(familyMembersProvider);
  }

  Future<void> deleteMember(String id) async {
    await _repository.deleteMember(id);
    _ref.invalidate(familyMembersProvider);
  }
}
