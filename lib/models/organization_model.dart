import 'package:cloud_firestore/cloud_firestore.dart';

/// A B2B customer: a company, association or collectivity that buys CyberFit
/// for its members. The owner creates it, admins manage members, members join
/// via an invite code.
class OrganizationModel {
  final String id;
  final String name;
  final String plan; // 'starter' | 'pro' | 'plus'
  final int seatLimit;
  final String ownerUid;
  final List<String> adminUids;
  final String inviteCode;
  final String billingEmail;
  final String? siren; // French company identifier (optional)
  final DateTime createdAt;
  final bool active;

  const OrganizationModel({
    required this.id,
    required this.name,
    this.plan = 'starter',
    this.seatLimit = 10,
    required this.ownerUid,
    this.adminUids = const [],
    required this.inviteCode,
    this.billingEmail = '',
    this.siren,
    required this.createdAt,
    this.active = true,
  });

  factory OrganizationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrganizationModel(
      id: doc.id,
      name: data['name'] ?? '',
      plan: data['plan'] ?? 'starter',
      seatLimit: data['seatLimit'] ?? 10,
      ownerUid: data['ownerUid'] ?? '',
      adminUids: List<String>.from(data['adminUids'] ?? []),
      inviteCode: data['inviteCode'] ?? '',
      billingEmail: data['billingEmail'] ?? '',
      siren: data['siren'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      active: data['active'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'plan': plan,
    'seatLimit': seatLimit,
    'ownerUid': ownerUid,
    'adminUids': adminUids,
    'inviteCode': inviteCode,
    'billingEmail': billingEmail,
    'siren': siren,
    'createdAt': Timestamp.fromDate(createdAt),
    'active': active,
  };

  OrganizationModel copyWith({
    String? name,
    String? plan,
    int? seatLimit,
    List<String>? adminUids,
    String? billingEmail,
    String? siren,
    bool? active,
  }) => OrganizationModel(
    id: id,
    name: name ?? this.name,
    plan: plan ?? this.plan,
    seatLimit: seatLimit ?? this.seatLimit,
    ownerUid: ownerUid,
    adminUids: adminUids ?? this.adminUids,
    inviteCode: inviteCode,
    billingEmail: billingEmail ?? this.billingEmail,
    siren: siren ?? this.siren,
    createdAt: createdAt,
    active: active ?? this.active,
  );
}

/// Aggregate, privacy-respecting statistics about an organization's members,
/// used for the admin dashboard and compliance reporting (NIS2 / assureurs).
class OrgStats {
  final int memberCount;
  final int seatLimit;
  final double averageScore;
  final double completionRate; // share of members who completed onboarding
  final int activeThisWeek;
  final int atRiskCount; // members with a low CyberFit score
  final Map<String, double> domainAverages; // avg score per cyber domain

  const OrgStats({
    required this.memberCount,
    required this.seatLimit,
    required this.averageScore,
    required this.completionRate,
    required this.activeThisWeek,
    required this.atRiskCount,
    required this.domainAverages,
  });

  int get seatsRemaining => (seatLimit - memberCount).clamp(0, seatLimit);
}
