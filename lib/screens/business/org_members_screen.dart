import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/organization_model.dart';
import '../../models/user_model.dart';
import '../../providers/organization_provider.dart';
import '../../providers/user_provider.dart';

class OrgMembersScreen extends ConsumerWidget {
  const OrgMembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final org = ref.watch(currentOrganizationProvider).valueOrNull;
    final membersAsync = ref.watch(orgMembersProvider);
    final currentUser = ref.watch(userStreamProvider).valueOrNull;
    final isAdmin = currentUser?.isOrgAdmin == true;

    return Scaffold(
      appBar: AppBar(title: const Text('Membres')),
      body: org == null
          ? const Center(child: Text('Aucune organisation'))
          : membersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Erreur : $e')),
              data: (members) => ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _InviteBanner(org: org, seatsUsed: members.length),
                  const SizedBox(height: 24),
                  Text(
                    'Membres (${members.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (members.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'Aucun membre pour le moment.\nPartagez le code d\'invitation.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withOpacity(0.5),
                              ),
                        ),
                      ),
                    )
                  else
                    ...members.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _MemberTile(
                          member: m,
                          org: org,
                          isSelf: m.uid == currentUser?.uid,
                          canManage: isAdmin,
                          ref: ref,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _InviteBanner extends StatelessWidget {
  final OrganizationModel org;
  final int seatsUsed;

  const _InviteBanner({required this.org, required this.seatsUsed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  org.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$seatsUsed/${org.seatLimit} sièges',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Code d\'invitation',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  org.inviteCode,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Share.share(
                  'Rejoignez notre organisation sur CyberFit avec le code '
                  '${org.inviteCode} pour renforcer votre sécurité numérique.',
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.share_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Partager',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final UserModel member;
  final OrganizationModel org;
  final bool isSelf;
  final bool canManage;
  final WidgetRef ref;

  const _MemberTile({
    required this.member,
    required this.org,
    required this.isSelf,
    required this.canManage,
    required this.ref,
  });

  bool get _isOwner => member.uid == org.ownerUid;
  bool get _isAdmin => org.adminUids.contains(member.uid);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final atRisk = member.currentScore < AppConstants.atRiskScoreThreshold;
    final dotColor = atRisk ? AppColors.error : AppColors.secondary;
    final name = member.displayName.isNotEmpty ? member.displayName : 'Anonyme';
    final showMenu = canManage && !_isOwner && !isSelf;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
            child: Text(
              name[0].toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        isSelf ? '$name (vous)' : name,
                        style: theme.textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_isOwner || _isAdmin) ...[
                      const SizedBox(width: 8),
                      _RoleBadge(label: _isOwner ? 'Propriétaire' : 'Admin'),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Score ${member.currentScore}/100',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (showMenu)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) async {
                if (value == 'admin') {
                  await ref.read(organizationServiceProvider).setAdmin(
                        org: org,
                        memberUid: member.uid,
                        isAdmin: !_isAdmin,
                      );
                  ref.invalidate(orgMembersProvider);
                  ref.invalidate(orgStatsProvider);
                } else if (value == 'remove') {
                  final confirmed = await _confirmRemove(context, name);
                  if (confirmed == true) {
                    await ref.read(organizationServiceProvider).removeMember(
                          org: org,
                          memberUid: member.uid,
                        );
                    ref.invalidate(orgMembersProvider);
                    ref.invalidate(orgStatsProvider);
                  }
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'admin',
                  child: Text(_isAdmin ? 'Rétrograder' : 'Promouvoir admin'),
                ),
                PopupMenuItem(
                  value: 'remove',
                  child: Text(
                    'Retirer de l\'organisation',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<bool?> _confirmRemove(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Retirer ce membre ?'),
        content: Text(
          '$name perdra l\'accès à l\'espace de votre organisation. '
          'Son compte CyberFit personnel reste inchangé.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String label;
  const _RoleBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }
}
