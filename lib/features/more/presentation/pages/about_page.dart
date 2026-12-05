import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/more');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.back,
                    onPressed: () => _back(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.about,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: AppLogo(
                      size: 68,
                      showWordmark: true,
                      showTagline: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppCard(
                    padding: const EdgeInsets.all(15),
                    child: Text(
                      l10n.aboutBody,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.65,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionHeader(title: l10n.ourVision),
                  const SizedBox(height: 8),
                  AppCard(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.canopySoft,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.visibility_outlined,
                            size: 17,
                            color: AppColors.canopy,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.visionBody,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.55,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SectionHeader(title: l10n.dataSources),
                  const SizedBox(height: 8),
                  AppCard(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.dataSourcesBody,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.55,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const _SourceRow(
                          icon: Icons.cloud_outlined,
                          label: 'Open-Meteo',
                        ),
                        const SizedBox(height: 6),
                        const _SourceRow(
                          icon: Icons.public_rounded,
                          label: 'FAO EcoCrop',
                        ),
                        const SizedBox(height: 6),
                        _SourceRow(
                          icon: Icons.menu_book_outlined,
                          label: l10n.bariCropGuidance,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  InfoBanner(
                    message: l10n.alertSourceNote,
                    tone: StatusTone.info,
                    icon: Icons.verified_outlined,
                  ),
                  const SizedBox(height: 10),
                  InfoBanner(
                    message: l10n.decisionSupport,
                    tone: StatusTone.caution,
                    icon: Icons.balance_outlined,
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: StatusChip(
                      label: l10n.sdgLabel,
                      tone: StatusTone.good,
                      icon: Icons.public_rounded,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${l10n.version} 1.0.0',
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: AppColors.inkFaint,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: AppColors.inkFaint,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.prototypeNotice,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: AppColors.inkFaint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: AppColors.inkMuted),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.inkMuted,
          ),
        ),
      ],
    );
  }
}
