import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';

/// Colour mapping shared by every status badge, matching the Tailwind classes
/// used across the web pages (emerald / amber / rose / sky).
Color statusColor(String? status) {
  switch ((status ?? '').toLowerCase()) {
    case 'active':
    case 'present':
    case 'approved':
    case 'completed':
    case 'paid':
      return AppColors.emerald;
    case 'pending':
    case 'processing':
    case 'late':
    case 'half_day':
    case 'half day':
      return AppColors.amber;
    case 'rejected':
    case 'absent':
    case 'inactive':
    case 'cancelled':
    case 'failed':
      return AppColors.rose;
    case 'on_leave':
    case 'on leave':
    case 'holiday':
      return AppColors.purple;
    default:
      return AppColors.sky;
  }
}

/// The `rounded-full` badge from the web tables.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.status,
    this.label,
    this.icon,
    this.dense = false,
  });

  final String? status;
  final String? label;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(
            label ?? Fmt.titleCase(status),
            style: TextStyle(
              color: color,
              fontSize: dense ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small square icon tile used beside metric labels.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 36,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size / 3.2),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}
