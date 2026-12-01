import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final DateTime createdAt;
  final int currentScore;
  final int currentStreak;
  final int longestStreak;
  final int totalPoints;
  final String level;
  final List<String> badges;
  final bool onboardingCompleted;
  final bool isPremium;
  final DateTime? lastActiveDate;
  final Map<String, int> scoreBreakdown;
  // RGPD / consent
  final String? consentVersion;
  final DateTime? consentAcceptedAt;
  final bool analyticsConsent;
  // B2B / organization
  final String? organizationId;
  final String? orgRole; // 'owner' | 'admin' | 'member'

  const UserModel({
    required this.uid,
    required this.email,
    this.displayName = '',
    required this.createdAt,
    this.currentScore = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.totalPoints = 0,
    this.level = 'beginner',
    this.badges = const [],
    this.onboardingCompleted = false,
    this.isPremium = false,
    this.lastActiveDate,
    this.scoreBreakdown = const {
      'passwords': 0,
      'authentication': 0,
      'privacy': 0,
      'emails': 0,
      'devices': 0,
    },
    this.consentVersion,
    this.consentAcceptedAt,
    this.analyticsConsent = false,
    this.organizationId,
    this.orgRole,
  });

  bool get belongsToOrganization => organizationId != null;
  bool get isOrgAdmin => orgRole == 'owner' || orgRole == 'admin';

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      currentScore: data['currentScore'] ?? 0,
      currentStreak: data['currentStreak'] ?? 0,
      longestStreak: data['longestStreak'] ?? 0,
      totalPoints: data['totalPoints'] ?? 0,
      level: data['level'] ?? 'beginner',
      badges: List<String>.from(data['badges'] ?? []),
      onboardingCompleted: data['onboardingCompleted'] ?? false,
      isPremium: data['isPremium'] ?? false,
      lastActiveDate: (data['lastActiveDate'] as Timestamp?)?.toDate(),
      scoreBreakdown: Map<String, int>.from(data['scoreBreakdown'] ?? {}),
      consentVersion: data['consentVersion'] as String?,
      consentAcceptedAt: (data['consentAcceptedAt'] as Timestamp?)?.toDate(),
      analyticsConsent: data['analyticsConsent'] ?? false,
      organizationId: data['organizationId'] as String?,
      orgRole: data['orgRole'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'email': email,
    'displayName': displayName,
    'createdAt': Timestamp.fromDate(createdAt),
    'currentScore': currentScore,
    'currentStreak': currentStreak,
    'longestStreak': longestStreak,
    'totalPoints': totalPoints,
    'level': level,
    'badges': badges,
    'onboardingCompleted': onboardingCompleted,
    'isPremium': isPremium,
    'lastActiveDate': lastActiveDate != null
        ? Timestamp.fromDate(lastActiveDate!)
        : null,
    'scoreBreakdown': scoreBreakdown,
    'consentVersion': consentVersion,
    'consentAcceptedAt': consentAcceptedAt != null
        ? Timestamp.fromDate(consentAcceptedAt!)
        : null,
    'analyticsConsent': analyticsConsent,
    'organizationId': organizationId,
    'orgRole': orgRole,
  };

  UserModel copyWith({
    String? displayName,
    int? currentScore,
    int? currentStreak,
    int? longestStreak,
    int? totalPoints,
    String? level,
    List<String>? badges,
    bool? onboardingCompleted,
    bool? isPremium,
    DateTime? lastActiveDate,
    Map<String, int>? scoreBreakdown,
    String? consentVersion,
    DateTime? consentAcceptedAt,
    bool? analyticsConsent,
    String? organizationId,
    String? orgRole,
  }) => UserModel(
    uid: uid,
    email: email,
    displayName: displayName ?? this.displayName,
    createdAt: createdAt,
    currentScore: currentScore ?? this.currentScore,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    totalPoints: totalPoints ?? this.totalPoints,
    level: level ?? this.level,
    badges: badges ?? this.badges,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    isPremium: isPremium ?? this.isPremium,
    lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    scoreBreakdown: scoreBreakdown ?? this.scoreBreakdown,
    consentVersion: consentVersion ?? this.consentVersion,
    consentAcceptedAt: consentAcceptedAt ?? this.consentAcceptedAt,
    analyticsConsent: analyticsConsent ?? this.analyticsConsent,
    organizationId: organizationId ?? this.organizationId,
    orgRole: orgRole ?? this.orgRole,
  );
}
