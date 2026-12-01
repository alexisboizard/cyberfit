import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';
import '../models/challenge_model.dart';
import '../models/badge_model.dart';
import '../models/guide_model.dart';
import '../models/quiz_model.dart';
import '../models/organization_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Users ---

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection(AppConstants.usersCollection).doc(uid);

  Future<UserModel?> getUser(String uid) async {
    final doc = await _userDoc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<void> createUser(UserModel user) =>
      _userDoc(user.uid).set(user.toFirestore());

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _userDoc(uid).update(data);

  Stream<UserModel?> userStream(String uid) =>
      _userDoc(uid).snapshots().map((doc) {
        if (!doc.exists) return null;
        return UserModel.fromFirestore(doc);
      });

  // --- Completed Challenges ---

  CollectionReference<Map<String, dynamic>> _completedChallenges(String uid) =>
      _userDoc(uid).collection(AppConstants.completedChallengesSubcollection);

  Future<void> addCompletedChallenge(
    String uid,
    CompletedChallenge completed,
  ) => _completedChallenges(
    uid,
  ).doc(completed.challengeId).set(completed.toFirestore());

  Future<List<CompletedChallenge>> getCompletedChallenges(String uid) async {
    final snapshot = await _completedChallenges(
      uid,
    ).orderBy('completedAt', descending: true).get();
    return snapshot.docs.map(CompletedChallenge.fromFirestore).toList();
  }

  Future<bool> isChallengeCompleted(String uid, String challengeId) async {
    final doc = await _completedChallenges(uid).doc(challengeId).get();
    return doc.exists;
  }

  // --- Challenges ---

  Future<List<ChallengeModel>> getChallenges({bool activeOnly = true}) async {
    Query<Map<String, dynamic>> query = _db.collection(
      AppConstants.challengesCollection,
    );
    if (activeOnly) {
      query = query.where('isActive', isEqualTo: true);
    }
    final snapshot = await query.orderBy('order').get();
    return snapshot.docs.map(ChallengeModel.fromFirestore).toList();
  }

  Future<ChallengeModel?> getChallenge(String id) async {
    final doc = await _db
        .collection(AppConstants.challengesCollection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return ChallengeModel.fromFirestore(doc);
  }

  // --- Badges ---

  Future<List<BadgeModel>> getBadges() async {
    final snapshot = await _db.collection(AppConstants.badgesCollection).get();
    return snapshot.docs.map(BadgeModel.fromFirestore).toList();
  }

  // --- Guides ---

  Future<List<GuideModel>> getGuides({
    String? category,
    String? platform,
  }) async {
    Query<Map<String, dynamic>> query = _db.collection(
      AppConstants.guidesCollection,
    );
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    if (platform != null) {
      query = query.where('platforms', arrayContains: platform);
    }
    final snapshot = await query.get();
    return snapshot.docs.map(GuideModel.fromFirestore).toList();
  }

  Future<GuideModel?> getGuide(String id) async {
    final doc = await _db
        .collection(AppConstants.guidesCollection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return GuideModel.fromFirestore(doc);
  }

  Future<void> incrementGuideViews(String id) => _db
      .collection(AppConstants.guidesCollection)
      .doc(id)
      .update({'views': FieldValue.increment(1)});

  // --- Quizzes ---

  Future<List<QuizModel>> getQuizzes({String? category}) async {
    Query<Map<String, dynamic>> query = _db
        .collection(AppConstants.quizzesCollection)
        .where('isActive', isEqualTo: true);
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    final snapshot = await query.get();
    return snapshot.docs.map(QuizModel.fromFirestore).toList();
  }

  Future<QuizModel?> getQuiz(String id) async {
    final doc = await _db.collection(AppConstants.quizzesCollection).doc(id).get();
    if (!doc.exists) return null;
    return QuizModel.fromFirestore(doc);
  }

  Future<bool> isQuizCompleted(String uid, String quizId) async {
    final doc = await _userDoc(uid)
        .collection(AppConstants.completedQuizzesSubcollection)
        .doc(quizId)
        .get();
    return doc.exists;
  }

  Future<void> addCompletedQuiz(String uid, String quizId, int score, int total) =>
      _userDoc(uid)
          .collection(AppConstants.completedQuizzesSubcollection)
          .doc(quizId)
          .set({
        'quizId': quizId,
        'score': score,
        'total': total,
        'completedAt': Timestamp.now(),
      });

  // --- Leaderboard ---

  Future<List<UserModel>> getLeaderboard({
    required String orderBy,
    int limit = 50,
  }) async {
    final snapshot = await _db
        .collection(AppConstants.usersCollection)
        .where('onboardingCompleted', isEqualTo: true)
        .orderBy(orderBy, descending: true)
        .limit(limit)
        .get();
    return snapshot.docs.map(UserModel.fromFirestore).toList();
  }

  // --- RGPD : consent ---

  Future<void> recordConsent(
    String uid, {
    required String version,
    required bool analyticsConsent,
  }) => _userDoc(uid).update({
    'consentVersion': version,
    'consentAcceptedAt': Timestamp.now(),
    'analyticsConsent': analyticsConsent,
  });

  Future<void> setAnalyticsConsent(String uid, bool value) =>
      _userDoc(uid).update({'analyticsConsent': value});

  // --- RGPD : data portability (export) ---

  /// Gathers everything CyberFit stores about a user into a plain map,
  /// ready to be serialized to JSON and handed to the user (art. 20 RGPD).
  Future<Map<String, dynamic>> exportUserData(String uid) async {
    final userDoc = await _userDoc(uid).get();
    final challenges = await _completedChallenges(uid).get();
    final quizzes = await _userDoc(uid)
        .collection(AppConstants.completedQuizzesSubcollection)
        .get();

    return {
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': userDoc.data() ?? {},
      'completedChallenges': challenges.docs.map((d) => d.data()).toList(),
      'completedQuizzes': quizzes.docs.map((d) => d.data()).toList(),
    };
  }

  // --- RGPD : erasure (right to be forgotten) ---

  /// Deletes the user's Firestore document and all its subcollections.
  /// The Firebase Auth account is deleted separately by AuthService.
  Future<void> deleteUserData(String uid) async {
    final challenges = await _completedChallenges(uid).get();
    final quizzes = await _userDoc(uid)
        .collection(AppConstants.completedQuizzesSubcollection)
        .get();

    final batch = _db.batch();
    for (final doc in challenges.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in quizzes.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_userDoc(uid));
    await batch.commit();
  }

  // --- B2B : organizations ---

  DocumentReference<Map<String, dynamic>> _orgDoc(String orgId) =>
      _db.collection(AppConstants.organizationsCollection).doc(orgId);

  Future<void> createOrganization(OrganizationModel org) =>
      _orgDoc(org.id).set(org.toFirestore());

  Future<OrganizationModel?> getOrganization(String orgId) async {
    final doc = await _orgDoc(orgId).get();
    if (!doc.exists) return null;
    return OrganizationModel.fromFirestore(doc);
  }

  Stream<OrganizationModel?> organizationStream(String orgId) =>
      _orgDoc(orgId).snapshots().map(
        (doc) => doc.exists ? OrganizationModel.fromFirestore(doc) : null,
      );

  Future<void> updateOrganization(String orgId, Map<String, dynamic> data) =>
      _orgDoc(orgId).update(data);

  Future<OrganizationModel?> findOrganizationByInviteCode(String code) async {
    final snapshot = await _db
        .collection(AppConstants.organizationsCollection)
        .where('inviteCode', isEqualTo: code.toUpperCase())
        .where('active', isEqualTo: true)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return OrganizationModel.fromFirestore(snapshot.docs.first);
  }

  Future<List<UserModel>> getOrganizationMembers(String orgId) async {
    final snapshot = await _db
        .collection(AppConstants.usersCollection)
        .where('organizationId', isEqualTo: orgId)
        .get();
    return snapshot.docs.map(UserModel.fromFirestore).toList();
  }

  Future<int> countOrganizationMembers(String orgId) async {
    final agg = await _db
        .collection(AppConstants.usersCollection)
        .where('organizationId', isEqualTo: orgId)
        .count()
        .get();
    return agg.count ?? 0;
  }

  Future<void> setUserOrganization(
    String uid, {
    required String? organizationId,
    required String? orgRole,
  }) => _userDoc(uid).update({
    'organizationId': organizationId,
    'orgRole': orgRole,
  });
}
