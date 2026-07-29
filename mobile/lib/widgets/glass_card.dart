import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// The mobile equivalent of the web `.glass-panel` class: translucent slate
/// surface, blurred backdrop and a hairline white border.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 20,
    this.borderColor,
    this.onTap,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? borderColor;
  final VoidCallback? onTap;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: gradient == null ? AppColors.surfaceGlass : null,
            gradient: gradient,
            borderRadius: radius,
            border: Border.all(color: borderColor ?? AppColors.border),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              splashColor: AppColors.sky.withValues(alpha: 0.06),
              highlightColor: AppColors.sky.withValues(alpha: 0.04),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ambient background glows that recreate the depth of the web dashboard.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.background),
      child: Stack(
        children: [
          Positioned(
            top: -160,
            left: -120,
            child: _Glow(color: AppColors.sky.withValues(alpha: 0.16), size: 360),
          ),
          Positioned(
            top: 180,
            right: -140,
            child: _Glow(color: AppColors.indigo.withValues(alpha: 0.14), size: 320),
          ),
          Positioned(
            bottom: -180,
            left: -60,
            child: _Glow(color: AppColors.purple.withValues(alpha: 0.10), size: 340),
          ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, Colors.transparent]),
        ),
      ),
    );
  }
}
