import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/language_toggle.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../fields/presentation/providers/fields_providers.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'C';
    final parts = trimmed.split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part.substring(0, 1)).join().toUpperCase();
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.signOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(sessionProvider.notifier).signOut();
    if (!context.mounted) return;
    context.go('/sign-in');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(sessionProvider).user;
    final displayName = user?.displayName(l10n.guestUser) ?? l10n.guestUser;
    final isGuest = user?.isGuest ?? true;
    final field = ref.watch(selectedFieldProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              l10n.moreTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 21,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.canopyGradient,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.canopy.withValues(alpha: 0.24),
                    blurRadius: 22,
                    offset: const Offset(0, 11),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: isGuest
                        ? const Icon(
                            Icons.person_outline_rounded,
                            size: 24,
                            color: Colors.white,
                          )
                        : Text(
                            _initials(displayName),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            if (isGuest) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  l10n.guestUser,
                                  style: const TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (user?.email.isNotEmpty ?? false)
                              ? user!.email
                              : l10n.guestNote,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: _SimpleRow(
                icon: Icons.credit_card_outlined,
                label: l10n.plansTitle,
                onTap: () => context.push('/plans'),
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(title: l10n.tools),
            const SizedBox(height: 8),
            AppCard(
              padding: const EdgeInsets.all(4),
              child: Column(
                children: [
                  _ToolTile(
                    icon: Icons.savings_outlined,
                    foreground: AppColors.warning,
                    background: AppColors.sunSoft,
                    title: l10n.plannerTitle,
                    subtitle: l10n.plannerToolDesc,
                    onTap: () => context.push('/planner'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _ToolTile(
                    icon: Icons.tune_rounded,
                    foreground: AppColors.water,
                    background: AppColors.waterSoft,
                    title: l10n.whatIfTitle,
                    subtitle: l10n.whatIfToolDesc,
                    onTap: () => context.push('/whatif'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _ToolTile(
                    icon: Icons.science_outlined,
                    foreground: AppColors.canopy,
                    background: AppColors.canopySoft,
                    title: l10n.soilTestTitle,
                    subtitle: l10n.soilToolDesc,
                    onTap: () {
                      if (field == null) {
                        context.push('/fields/new');
                      } else {
                        context.push('/fields/${field.id}/soil');
                      }
                    },
                  ),
                  const Divider(height: 1, indent: 56),
                  _ToolTile(
                    icon: Icons.notifications_active_outlined,
                    foreground: AppColors.danger,
                    background: AppColors.dangerSoft,
                    title: l10n.alertsTitle,
                    subtitle: l10n.alertsToolDesc,
                    onTap: () => context.go('/alerts'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(title: l10n.settings),
            const SizedBox(height: 8),
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.translate_rounded,
                        size: 18,
                        color: AppColors.canopy,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.languageSettings,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const LanguageToggle(),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 6),
                  _SimpleRow(
                    icon: Icons.info_outline_rounded,
                    label: l10n.about,
                    onTap: () => context.push('/about'),
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        l10n.version,
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        '1.0.0',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: TextButton.icon(
                onPressed: () => _signOut(context, ref),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                ),
                icon: const Icon(Icons.logout_rounded, size: 17),
                label: Text(l10n.signOut),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: AppLogo(
                size: 44,
                showWordmark: true,
                showTagline: true,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: StatusChip(
                label: l10n.sdgLabel,
                tone: StatusTone.brand,
                icon: Icons.public_rounded,
                dense: true,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                l10n.prototypeNotice,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 9,
                  color: AppColors.inkFaint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.foreground,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color foreground;
  final Color background;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: foreground),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}

class _SimpleRow extends StatelessWidget {
  const _SimpleRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 17, color: AppColors.canopy),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}
