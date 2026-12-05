import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/language_pill_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _pageController = PageController();
  int _index = 0;

  static const _slideCount = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(sessionProvider.notifier).completeOnboarding();
    context.go('/sign-in');
  }

  void _next() {
    if (_index == _slideCount - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slides = [
      (
        title: l10n.onboardingTitle1,
        body: l10n.onboardingBody1,
        art: const _SoilArt(),
      ),
      (
        title: l10n.onboardingTitle2,
        body: l10n.onboardingBody2,
        art: const _WeatherArt(),
      ),
      (
        title: l10n.onboardingTitle3,
        body: l10n.onboardingBody3,
        art: const _PlannerArt(),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 4),
              child: Row(
                children: [
                  const AppLogo(size: 32),
                  const SizedBox(width: 8),
                  Text(
                    l10n.appName,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  const LanguagePillButton(),
                  const SizedBox(width: 2),
                  TextButton(onPressed: _finish, child: Text(l10n.skip)),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slideCount,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, index) {
                  final slide = slides[index];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final minHeight = constraints.maxHeight - 24;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: minHeight < 0 ? 0 : minHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              slide.art,
                              const SizedBox(height: 28),
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineLarge,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                slide.body,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppColors.inkMuted,
                                      height: 1.55,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _slideCount; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          width: i == _index ? 22 : 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.canopy
                                : AppColors.line,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: _index == _slideCount - 1
                        ? l10n.getStarted
                        : l10n.next,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _next,
                  ),
                  if (_index == _slideCount - 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: TextButton(
                        onPressed: () => context.push('/plans'),
                        child: Text(l10n.viewPlans),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtShell extends StatelessWidget {
  const _ArtShell({required this.gradient, required this.children});

  final Gradient gradient;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withValues(alpha: 0.32),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(
              top: -54,
              right: -34,
              child: _Ring(size: 156, opacity: 0.14),
            ),
            Positioned(
              bottom: -70,
              left: -36,
              child: _Ring(size: 190, opacity: 0.10),
            ),
            Positioned(
              top: 26,
              left: 24,
              child: _Ring(size: 44, opacity: 0.12),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 1.4,
        ),
      ),
    );
  }
}

class _ArtCard extends StatelessWidget {
  const _ArtCard({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    const size = 34.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, size: size * 0.52, color: foreground),
    );
  }
}

class _SoilArt extends StatelessWidget {
  const _SoilArt();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _ArtShell(
      gradient: AppColors.canopyGradient,
      children: [
        Center(
          child: _ArtCard(
            width: 228,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _IconBubble(
                      icon: Icons.science_outlined,
                      foreground: AppColors.canopy,
                      background: AppColors.canopySoft,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.readingSummary,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l10n.simulatedReadingLabel,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),
                _MetricRow(
                  label: l10n.ph,
                  value: AppFormatters.number(context, 7.2, digits: 1),
                ),
                const SizedBox(height: 9),
                _MetricRow(
                  label: l10n.ec,
                  value:
                      '${AppFormatters.number(context, 1.4, digits: 1)} dS/m',
                ),
                const SizedBox(height: 9),
                _MetricRow(
                  label: l10n.moisture,
                  value: AppFormatters.percent(context, 32),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 22,
          left: 18,
          child: _FloatBadge(
            icon: Icons.check_circle_outline_rounded,
            label: l10n.good,
            foreground: AppColors.success,
          ),
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.inkMuted),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.success,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _WeatherArt extends StatelessWidget {
  const _WeatherArt();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    const icons = [
      Icons.wb_sunny_rounded,
      Icons.wb_cloudy_rounded,
      Icons.water_drop_rounded,
      Icons.water_drop_rounded,
    ];
    const colors = [
      AppColors.sun,
      AppColors.inkMuted,
      AppColors.water,
      AppColors.water,
    ];
    const temps = [29, 27, 25, 26];

    return _ArtShell(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF075985), Color(0xFF0E7490)],
      ),
      children: [
        Center(
          child: _ArtCard(
            width: 274,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const _IconBubble(
                      icon: Icons.cloud_outlined,
                      foreground: AppColors.water,
                      background: AppColors.waterSoft,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.next7Days,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.wb_sunny_rounded,
                      size: 18,
                      color: AppColors.sun,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (var i = 0; i < 4; i++)
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              AppFormatters.weekday(
                                context,
                                now.add(Duration(days: i)),
                              ),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.inkMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Icon(icons[i], size: 19, color: colors[i]),
                            const SizedBox(height: 6),
                            Text(
                              '${AppFormatters.number(context, temps[i])}°',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.waterSoft.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.umbrella_outlined,
                        size: 14,
                        color: AppColors.water,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.heavyRainRisk,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.water,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 24,
          right: 18,
          child: Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.sun,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.wb_sunny_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlannerArt extends StatelessWidget {
  const _PlannerArt();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      (
        name: context.l10n.onboardingMustard,
        fraction: 0.92,
        amount: 8400,
        color: AppColors.canopy,
      ),
      (
        name: context.l10n.onboardingLentil,
        fraction: 0.74,
        amount: 6200,
        color: AppColors.leaf,
      ),
      (
        name: context.l10n.onboardingMungBean,
        fraction: 0.58,
        amount: 4800,
        color: AppColors.sun,
      ),
    ];

    return _ArtShell(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF92400E), Color(0xFFB45309)],
      ),
      children: [
        Center(
          child: _ArtCard(
            width: 254,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.plannerResults,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 18,
                      color: AppColors.canopy,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < rows.length; i++) ...[
                  _PlanBar(row: rows[i]),
                  if (i != rows.length - 1) const SizedBox(height: 11),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          right: 18,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.savings_outlined,
              color: AppColors.warning,
              size: 21,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanBar extends StatelessWidget {
  const _PlanBar({required this.row});

  final ({String name, double fraction, int amount, Color color}) row;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                row.name,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.inkMuted,
                ),
              ),
            ),
            Text(
              AppFormatters.money(context, row.amount),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: row.fraction,
            minHeight: 6,
            backgroundColor: AppColors.lineSoft,
            valueColor: AlwaysStoppedAnimation(row.color),
          ),
        ),
      ],
    );
  }
}

class _FloatBadge extends StatelessWidget {
  const _FloatBadge({
    required this.icon,
    required this.label,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
