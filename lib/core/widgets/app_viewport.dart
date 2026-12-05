import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Keeps the mobile layout intact when the prototype is opened on a laptop
/// browser: the app runs inside a phone-sized frame on wide screens.
class AppViewport extends StatelessWidget {
  const AppViewport({super.key, required this.child, this.frameWidth = 460});

  final Widget child;
  final double frameWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) return child;

        final height = math.max(
          360.0,
          math.min(constraints.maxHeight - 48, 900.0),
        );

        return DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: Stack(
            children: [
              Positioned(
                top: -140,
                right: -100,
                child: _Glow(
                  size: 380,
                  color: AppColors.leaf.withValues(alpha: 0.22),
                ),
              ),
              Positioned(
                bottom: -180,
                left: -120,
                child: _Glow(
                  size: 460,
                  color: AppColors.water.withValues(alpha: 0.3),
                ),
              ),
              Center(
                child: Container(
                  width: math.min(frameWidth, constraints.maxWidth - 48),
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.38),
                        blurRadius: 70,
                        spreadRadius: 4,
                        offset: const Offset(0, 26),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Material(color: AppColors.mist, child: child),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}
