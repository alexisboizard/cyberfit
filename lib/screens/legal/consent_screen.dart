import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _accepted = false;
  bool _analytics = false;
  bool _submitting = false;

  Future<void> _continue() async {
    final uid = ref.read(authStateProvider).valueOrNull?.uid;
    if (uid == null) return;

    setState(() => _submitting = true);
    try {
      await ref.read(firestoreServiceProvider).recordConsent(
            uid,
            version: AppConstants.currentConsentVersion,
            analyticsConsent: _analytics,
          );
      if (!mounted) return;
      context.go('/home');
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Une erreur est survenue : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gradient icon badge
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.primary, AppColors.primaryDark],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.privacy_tip_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Votre vie privée, notre priorité',
                      style: theme.textTheme.displaySmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Avant de continuer, prenez un instant pour découvrir '
                      'comment CyberFit protège et utilise vos données. Votre '
                      'accord est nécessaire pour accéder à l\'application.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Summary block
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _SummaryBullet(
                            icon: Icons.lock_rounded,
                            text: 'Vos données sont chiffrées et stockées en '
                                'sécurité.',
                          ),
                          SizedBox(height: 16),
                          _SummaryBullet(
                            icon: Icons.block_rounded,
                            text: 'Aucune revente de vos données personnelles, '
                                'jamais.',
                          ),
                          SizedBox(height: 16),
                          _SummaryBullet(
                            icon: Icons.smartphone_rounded,
                            text: 'Les outils de sécurité s\'exécutent '
                                'localement sur votre appareil.',
                          ),
                          SizedBox(height: 16),
                          _SummaryBullet(
                            icon: Icons.delete_sweep_rounded,
                            text: 'Droit à l\'effacement de vos données à tout '
                                'moment.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Document links
                    _DocumentLink(
                      label: 'Politique de confidentialité',
                      onTap: () => context.push('/legal/privacy'),
                    ),
                    const SizedBox(height: 12),
                    _DocumentLink(
                      label: 'Conditions d\'utilisation',
                      onTap: () => context.push('/legal/terms'),
                    ),
                    const SizedBox(height: 24),

                    // Required consent
                    _ConsentCheckbox(
                      value: _accepted,
                      onChanged: (v) => setState(() => _accepted = v),
                      label: 'J\'ai lu et j\'accepte la politique de '
                          'confidentialité et les CGU.',
                    ),
                    const SizedBox(height: 4),

                    // Optional analytics
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _analytics,
                      onChanged: (v) => setState(() => _analytics = v),
                      title: Text(
                        'Autoriser la mesure d\'audience anonyme pour améliorer '
                        'l\'app',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Continue button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: (_accepted && !_submitting) ? _continue : null,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Continuer'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBullet extends StatelessWidget {
  final IconData icon;
  final String text;
  const _SummaryBullet({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
          ),
        ),
      ],
    );
  }
}

class _DocumentLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _DocumentLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.dividerColor.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.description_outlined,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: theme.textTheme.titleSmall),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsentCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;
  const _ConsentCheckbox({
    required this.value,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
