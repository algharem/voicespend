import '../entities/family_member_entity.dart';

abstract class FamilyRepository {
  Future<List<FamilyMemberEntity>> getAllMembers();
  Future<FamilyMemberEntity?> getMemberById(String id);
  Future<void> addMember(FamilyMemberEntity member);
  Future<void> updateMember(FamilyMemberEntity member);
  Future<void> deleteMember(String id);
}
