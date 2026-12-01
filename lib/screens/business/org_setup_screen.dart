import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/user_provider.dart';
import '../../providers/organization_provider.dart';
import '../../services/organization_service.dart';

enum _OrgSetupMode { create, join }

class OrgSetupScreen extends ConsumerStatefulWidget {
  const OrgSetupScreen({super.key});

  @override
  ConsumerState<OrgSetupScreen> createState() => _OrgSetupScreenState();
}

class _OrgSetupScreenState extends ConsumerState<OrgSetupScreen> {
  _OrgSetupMode _mode = _OrgSetupMode.create;

  final _nameController = TextEditingController();
  final _sirenController = TextEditingController();
  final _codeController = TextEditingController();

  String _selectedPlan = 'starter';
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _sirenController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final user = ref.read(userStreamProvider).valueOrNull;
    if (user == null) {
      _showError('Utilisateur introuvable. Reconnectez-vous.');
      return;
    }
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError('Le nom de l\'organisation est requis.');
      return;
    }
    final siren = _sirenController.text.trim();

    setState(() => _loading = true);
    try {
      await ref.read(organizationServiceProvider).createOrganization(
            owner: user,
            name: name,
            plan: _selectedPlan,
            siren: siren.isEmpty ? null : siren,
          );
      if (mounted) context.go('/business');
    } on OrgException catch (e) {
      _showError(e.toString());
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _join() async {
    final user = ref.read(userStreamProvider).valueOrNull;
    if (user == null) {
      _showError('Utilisateur introuvable. Reconnectez-vous.');
      return;
    }
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      _showError('Saisissez un code d\'invitation.');
      return;
    }

    setState(() => _loading = true);
    try {
      await ref.read(organizationServiceProvider).joinByInviteCode(
            user: user,
            code: code,
          );
      if (mounted) context.go('/business');
    } on OrgException catch (e) {
      _showError(e.toString());
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'CyberFit Business',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Value-prop banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.apartment_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sensibilisez votre équipe.',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Pilotez votre conformité.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Mode selector
              SegmentedButton<_OrgSetupMode>(
                segments: const [
                  ButtonSegment(
                    value: _OrgSetupMode.create,
                    label: Text('Créer'),
                    icon: Icon(Icons.add_business_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: _OrgSetupMode.join,
                    label: Text('Rejoindre'),
                    icon: Icon(Icons.group_add_rounded, size: 18),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selected) {
                  setState(() => _mode = selected.first);
                },
              ),
              const SizedBox(height: 24),

              if (_mode == _OrgSetupMode.create)
                _buildCreate(theme)
              else
                _buildJoin(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreate(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nom de l\'organisation',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Ex : Mairie de Belley',
            prefixIcon: Icon(Icons.business_rounded),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'SIREN (optionnel)',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _sirenController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: '9 chiffres',
            prefixIcon: Icon(Icons.badge_outlined),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Formule',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        ...AppConstants.businessPlans.map((plan) => _PlanTile(
              plan: plan,
              selected: _selectedPlan == plan,
              onTap: () => setState(() => _selectedPlan = plan),
            )),
        const SizedBox(height: 8),
        Text(
          'Le paiement sera configuré ultérieurement.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 24),
        _PrimaryButton(
          label: 'Créer l\'organisation',
          loading: _loading,
          onPressed: _create,
        ),
      ],
    );
  }

  Widget _buildJoin(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Code d\'invitation',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Demandez le code à 6 caractères à l\'administrateur de votre '
          'organisation.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _codeController,
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          maxLength: 6,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 8,
          ),
          decoration: const InputDecoration(
            hintText: 'XXXXXX',
            counterText: '',
          ),
        ),
        const SizedBox(height: 24),
        _PrimaryButton(
          label: 'Rejoindre',
          loading: _loading,
          onPressed: _join,
        ),
      ],
    );
  }
}

class _PlanTile extends StatelessWidget {
  final String plan;
  final bool selected;
  final VoidCallback onTap;

  const _PlanTile({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = AppConstants.businessPlanLabels[plan] ?? plan;
    final seats = AppConstants.businessPlanSeats[plan] ?? 0;
    final price = AppConstants.businessPlanMonthlyPrice[plan] ?? 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withOpacity(0.08)
              : theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary.withOpacity(0.4)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withOpacity(0.3),
              size: 22,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Jusqu\'à $seats sièges',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$price €/mois',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: selected ? theme.colorScheme.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  const _PrimaryButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}
