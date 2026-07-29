import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';

/// Circular initials badge, matching the avatar treatment in the web employee
/// table and sidebar footer.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 42,
    this.color = AppColors.indigoLight,
    this.gradient,
  });

  const InitialsAvatar.brand({super.key, required this.name, this.size = 42})
      : color = Colors.white,
        gradient = AppColors.brandGradient;

  final String? name;
  final double size;
  final Color color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient,
        color: gradient == null ? color.withValues(alpha: 0.16) : null,
        border: gradient == null
            ? Border.all(color: color.withValues(alpha: 0.30))
            : null,
      ),
      child: Text(
        Fmt.initials(name),
        style: TextStyle(
          color: color,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
