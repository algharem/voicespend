import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../domain/entities/family_member_entity.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../providers/family_provider.dart';

class FamilyPage extends ConsumerWidget {
  const FamilyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final familyMembers = ref.watch(familyMembersProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Members'),
      ),
      body: familyMembers.when(
        data: (members) {
          if (members.isEmpty) {
            return EmptyState(
              icon: Icons.family_restroom,
              title: 'No family members',
              subtitle: 'Add family members to track their expenses',
              action: FilledButton.icon(
                onPressed: () => _showAddMemberDialog(context, ref),
                icon: const Icon(Icons.person_add),
                label: const Text('Add Member'),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            itemCount: members.length,
            itemBuilder: (context, index) {
              final member = members[index];
              return _MemberCard(
                member: member,
                onDelete: () =>
                    ref.read(familyActionsProvider).deleteMember(member.id),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMemberDialog(context, ref),
        child: const Icon(Icons.person_add),
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    FamilyRole selectedRole = FamilyRole.father;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Family Member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Enter member name',
              ),
            ),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setState) =>
                  DropdownButtonFormField<FamilyRole>(
                value: selectedRole,
                decoration: const InputDecoration(labelText: 'Role'),
                items: FamilyRole.values.map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(
                        role.name[0].toUpperCase() + role.name.substring(1)),
                  );
                }).toList(),
                onChanged: (value) => setState(() => selectedRole = value!),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final member = FamilyMemberEntity(
                  id: const Uuid().v4(),
                  name: nameController.text,
                  role: selectedRole,
                );
                ref.read(familyActionsProvider).addMember(member);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final FamilyMemberEntity member;
  final VoidCallback onDelete;

  const _MemberCard({required this.member, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
          child: Text(
            member.name[0].toUpperCase(),
            style: TextStyle(color: theme.colorScheme.primary),
          ),
        ),
        title: Text(member.name, style: AppTypography.titleMedium),
        subtitle: Text(
          member.role.name[0].toUpperCase() + member.role.name.substring(1),
          style: AppTypography.bodySmall.copyWith(color: Colors.grey),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
