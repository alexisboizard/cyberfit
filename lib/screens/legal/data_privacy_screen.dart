import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';

class DataPrivacyScreen extends ConsumerStatefulWidget {
  const DataPrivacyScreen({super.key});

  @override
  ConsumerState<DataPrivacyScreen> createState() => _DataPrivacyScreenState();
}

class _DataPrivacyScreenState extends ConsumerState<DataPrivacyScreen> {
  bool _exporting = false;
  bool _deleting = false;

  Future<void> _exportData() async {
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;

    setState(() => _exporting = true);
    try {
      final data = await ref.read(firestoreServiceProvider).exportUserData(uid);
      final json = const JsonEncoder.withIndent('  ').convert(data);

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/cyberfit_donnees.json');
      await file.writeAsString(json);

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        subject: 'Mes données CyberFit',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de l\'export : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _setAnalyticsConsent(bool value) async {
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;
    try {
      await ref.read(firestoreServiceProvider).setAnalyticsConsent(uid, value);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible de mettre à jour le choix : $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer votre compte ?'),
        content: const Text(
          'Cette action est irréversible. Toutes vos données '
          '(profil, progression, défis et quiz complétés) seront '
          'définitivement supprimées.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;

    setState(() => _deleting = true);
    try {
      await ref.read(firestoreServiceProvider).deleteUserData(uid);
      await ref.read(authServiceProvider).deleteAccount();
      // The auth stream redirects to /login automatically.
      if (mounted && context.canPop()) context.pop();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final message = e.code == 'requires-recent-login'
          ? 'Veuillez vous reconnecter puis réessayer la suppression.'
          : 'Échec de la suppression : ${e.message ?? e.code}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de la suppression : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analyticsConsent =
        ref.watch(userStreamProvider).valueOrNull?.analyticsConsent ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Mes données')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            'Vous gardez le contrôle de vos données personnelles, '
            'conformément au RGPD.',
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),

          // 1. Export
          _ActionTile(
            icon: Icons.download_rounded,
            iconColor: theme.colorScheme.primary,
            title: 'Exporter mes données',
            description:
                'Téléchargez une copie de toutes vos données au format JSON '
                '(droit à la portabilité, art. 20).',
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _exporting ? null : _exportData,
                icon: _exporting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(_exporting ? 'Préparation…' : 'Exporter'),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Analytics consent
          _ActionTile(
            icon: Icons.insights_rounded,
            iconColor: AppColors.secondary,
            title: 'Mesure d\'audience',
            description:
                'Autoriser la collecte de statistiques anonymes pour '
                'améliorer CyberFit.',
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: analyticsConsent,
              onChanged: _setAnalyticsConsent,
              title: Text(
                analyticsConsent ? 'Activée' : 'Désactivée',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Delete account
          _ActionTile(
            icon: Icons.delete_forever_rounded,
            iconColor: theme.colorScheme.error,
            title: 'Supprimer mon compte',
            description:
                'Effacement définitif de votre compte et de toutes vos '
                'données (droit à l\'effacement, art. 17).',
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _deleting ? null : _confirmDelete,
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                  side: BorderSide(
                    color: theme.colorScheme.error.withOpacity(0.5),
                  ),
                ),
                icon: _deleting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.error,
                        ),
                      )
                    : const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(
                  _deleting ? 'Suppression…' : 'Supprimer définitivement',
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          Center(
            child: TextButton(
              onPressed: () => context.push('/legal/privacy'),
              child: const Text('Consulter la politique de confidentialité'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final Widget child;

  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
