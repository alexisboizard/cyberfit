import 'dart:math';
import '../core/constants/app_constants.dart';
import '../models/organization_model.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class OrgException implements Exception {
  final String message;
  OrgException(this.message);
  @override
  String toString() => message;
}

/// Business logic for the B2B side: organizations, membership and the
/// aggregate reporting admins need for compliance.
class OrganizationService {
  final FirestoreService _firestore;

  OrganizationService(this._firestore);

  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  String _generateInviteCode() {
    final rand = Random.secure();
    return List.generate(6, (_) => _alphabet[rand.nextInt(_alphabet.length)])
        .join();
  }

  /// Creates a new organization and makes [owner] its owner.
  Future<OrganizationModel> createOrganization({
    required UserModel owner,
    required String name,
    String plan = 'starter',
    String? siren,
    String? billingEmail,
  }) async {
    if (owner.belongsToOrganization) {
      throw OrgException('Vous appartenez déjà à une organisation.');
    }
    if (name.trim().isEmpty) {
      throw OrgException('Le nom de l\'organisation est requis.');
    }

    final orgId = 'org_${DateTime.now().millisecondsSinceEpoch}_${owner.uid.substring(0, 4)}';
    final org = OrganizationModel(
      id: orgId,
      name: name.trim(),
      plan: plan,
      seatLimit: AppConstants.businessPlanSeats[plan] ?? 10,
      ownerUid: owner.uid,
      adminUids: [owner.uid],
      inviteCode: _generateInviteCode(),
      billingEmail: billingEmail ?? owner.email,
      siren: siren,
      createdAt: DateTime.now(),
    );

    await _firestore.createOrganization(org);
    await _firestore.setUserOrganization(
      owner.uid,
      organizationId: orgId,
      orgRole: 'owner',
    );
    return org;
  }

  /// Joins an organization by its invite code, enforcing the seat limit.
  Future<OrganizationModel> joinByInviteCode({
    required UserModel user,
    required String code,
  }) async {
    if (user.belongsToOrganization) {
      throw OrgException('Vous appartenez déjà à une organisation.');
    }
    final org = await _firestore.findOrganizationByInviteCode(code.trim());
    if (org == null) {
      throw OrgException('Code d\'invitation invalide.');
    }
    final count = await _firestore.countOrganizationMembers(org.id);
    if (count >= org.seatLimit) {
      throw OrgException(
        'Cette organisation a atteint sa limite de ${org.seatLimit} sièges.',
      );
    }
    await _firestore.setUserOrganization(
      user.uid,
      organizationId: org.id,
      orgRole: 'member',
    );
    return org;
  }

  /// Removes a member (or lets a member leave). The owner cannot be removed.
  Future<void> removeMember({
    required OrganizationModel org,
    required String memberUid,
  }) async {
    if (memberUid == org.ownerUid) {
      throw OrgException('Le propriétaire ne peut pas être retiré.');
    }
    await _firestore.setUserOrganization(
      memberUid,
      organizationId: null,
      orgRole: null,
    );
    if (org.adminUids.contains(memberUid)) {
      final updated = List<String>.from(org.adminUids)..remove(memberUid);
      await _firestore.updateOrganization(org.id, {'adminUids': updated});
    }
  }

  Future<void> setAdmin({
    required OrganizationModel org,
    required String memberUid,
    required bool isAdmin,
  }) async {
    if (memberUid == org.ownerUid) return; // owner is always admin
    final admins = List<String>.from(org.adminUids);
    if (isAdmin) {
      if (!admins.contains(memberUid)) admins.add(memberUid);
    } else {
      admins.remove(memberUid);
    }
    await _firestore.updateOrganization(org.id, {'adminUids': admins});
    await _firestore.setUserOrganization(
      memberUid,
      organizationId: org.id,
      orgRole: isAdmin ? 'admin' : 'member',
    );
  }

  Future<List<UserModel>> getMembers(String orgId) =>
      _firestore.getOrganizationMembers(orgId);

  /// Computes aggregate, privacy-respecting stats for the admin dashboard.
  Future<OrgStats> computeStats(OrganizationModel org) async {
    final members = await _firestore.getOrganizationMembers(org.id);
    if (members.isEmpty) {
      return OrgStats(
        memberCount: 0,
        seatLimit: org.seatLimit,
        averageScore: 0,
        completionRate: 0,
        activeThisWeek: 0,
        atRiskCount: 0,
        domainAverages: const {},
      );
    }

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));

    double scoreSum = 0;
    int onboarded = 0;
    int activeThisWeek = 0;
    int atRisk = 0;
    final domainSums = <String, double>{};
    final domainCounts = <String, int>{};

    for (final m in members) {
      scoreSum += m.currentScore;
      if (m.onboardingCompleted) onboarded++;
      if (m.lastActiveDate != null && m.lastActiveDate!.isAfter(weekAgo)) {
        activeThisWeek++;
      }
      if (m.currentScore < AppConstants.atRiskScoreThreshold) atRisk++;
      m.scoreBreakdown.forEach((domain, value) {
        domainSums[domain] = (domainSums[domain] ?? 0) + value;
        domainCounts[domain] = (domainCounts[domain] ?? 0) + 1;
      });
    }

    final domainAverages = <String, double>{};
    for (final domain in domainSums.keys) {
      domainAverages[domain] = domainSums[domain]! / domainCounts[domain]!;
    }

    return OrgStats(
      memberCount: members.length,
      seatLimit: org.seatLimit,
      averageScore: scoreSum / members.length,
      completionRate: onboarded / members.length,
      activeThisWeek: activeThisWeek,
      atRiskCount: atRisk,
      domainAverages: domainAverages,
    );
  }

  /// Builds a plain-text compliance report (for NIS2 / cyber-insurance files).
  String buildComplianceReport(OrganizationModel org, OrgStats stats) {
    final now = DateTime.now();
    final date = '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year}';
    final buffer = StringBuffer()
      ..writeln('RAPPORT DE SENSIBILISATION CYBER — CyberFit')
      ..writeln('=' * 48)
      ..writeln('Organisation : ${org.name}')
      ..writeln('Plan : ${AppConstants.businessPlanLabels[org.plan] ?? org.plan}')
      ..writeln('Date du rapport : $date')
      ..writeln('')
      ..writeln('INDICATEURS AGRÉGÉS')
      ..writeln('-' * 48)
      ..writeln('Membres actifs : ${stats.memberCount} / ${org.seatLimit} sièges')
      ..writeln('Score CyberFit moyen : ${stats.averageScore.toStringAsFixed(1)}/100')
      ..writeln('Taux de complétion du diagnostic : '
          '${(stats.completionRate * 100).toStringAsFixed(0)}%')
      ..writeln('Membres actifs cette semaine : ${stats.activeThisWeek}')
      ..writeln('Membres à risque (score < ${AppConstants.atRiskScoreThreshold}) : '
          '${stats.atRiskCount}')
      ..writeln('')
      ..writeln('SCORE MOYEN PAR DOMAINE')
      ..writeln('-' * 48);
    stats.domainAverages.forEach((domain, avg) {
      final label = AppConstants.scoreDomainLabels[domain] ?? domain;
      buffer.writeln('$label : ${avg.toStringAsFixed(1)}/20');
    });
    buffer
      ..writeln('')
      ..writeln('Ce rapport présente des indicateurs agrégés et anonymisés. '
          'Il ne constitue pas une certification de sécurité.')
      ..writeln('Généré par CyberFit — ${AppConstants.companyEmail}');
    return buffer.toString();
  }
}
