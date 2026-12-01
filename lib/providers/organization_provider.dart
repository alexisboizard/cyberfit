import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/organization_model.dart';
import '../models/user_model.dart';
import '../services/organization_service.dart';
import 'auth_provider.dart';
import 'user_provider.dart';

final organizationServiceProvider = Provider<OrganizationService>(
  (ref) => OrganizationService(ref.watch(firestoreServiceProvider)),
);

/// The organization the current user belongs to, as a live stream.
final currentOrganizationProvider = StreamProvider<OrganizationModel?>((ref) {
  final user = ref.watch(userStreamProvider).valueOrNull;
  if (user == null || user.organizationId == null) {
    return Stream.value(null);
  }
  return ref
      .watch(firestoreServiceProvider)
      .organizationStream(user.organizationId!);
});

/// Members of the current user's organization (admin views).
final orgMembersProvider = FutureProvider<List<UserModel>>((ref) async {
  final org = ref.watch(currentOrganizationProvider).valueOrNull;
  if (org == null) return [];
  return ref.watch(organizationServiceProvider).getMembers(org.id);
});

/// Aggregate statistics for the current organization (admin dashboard).
final orgStatsProvider = FutureProvider<OrgStats?>((ref) async {
  final org = ref.watch(currentOrganizationProvider).valueOrNull;
  if (org == null) return null;
  return ref.watch(organizationServiceProvider).computeStats(org);
});
