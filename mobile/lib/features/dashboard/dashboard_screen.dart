import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/hrms_repository.dart';
import '../../models/dashboard_stats.dart';
import '../../models/leave_application.dart';
import '../../state/session.dart';
import '../../widgets/async_content.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/page_header.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_pill.dart';

/// Mobile counterpart of `frontend/pages/dashboard.vue`.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardStats> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<HrmsRepository>().dashboard();
  }

  void _reload() {
    setState(() => _future = context.read<HrmsRepository>().dashboard());
  }

  Future<void> _refresh() async {
    final future = context.read<HrmsRepository>().dashboard();
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // The error state is rendered by AsyncContent.
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.sky,
      backgroundColor: AppColors.surface,
      child: AsyncContent<DashboardStats>(
        future: _future,
        onRetry: _reload,
        loadingLabel: 'Aggregating metrics from the REST API…',
        builder: (context, stats) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            PageHeader(
              title: 'Enterprise Overview',
              subtitle: session.demoMode
                  ? 'Sample metrics — sign in to load live data from the Laravel API.'
                  : 'Real-time metrics from the Laravel Sanctum REST API backend',
            ),
            const SizedBox(height: 20),
            _StatGrid(stats: stats, onNavigate: widget.onNavigate),
            const SizedBox(height: 14),
            _AttendanceSnapshot(stats: stats),
            const SizedBox(height: 14),
            _QuickActions(onNavigate: widget.onNavigate),
            const SizedBox(height: 22),
            SectionHeading(
              title: 'Pending Approvals',
              count: stats.pendingLeaves,
              trailing: TextButton(
                onPressed: () => widget.onNavigate(3),
                child: const Text('View all'),
              ),
            ),
            const SizedBox(height: 10),
            if (stats.recentLeaves.isEmpty)
              const EmptyState(
                icon: Icons.inbox_rounded,
                title: 'Nothing waiting on you',
                message: 'Leave applications needing approval will appear here.',
              )
            else
              for (final leave in stats.recentLeaves)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ApprovalRow(
                    leave: leave,
                    onTap: () => widget.onNavigate(3),
                  ),
                ),
            const SizedBox(height: 12),
            SectionHeading(
              title: 'Latest Payroll Run',
              trailing: TextButton(
                onPressed: () => widget.onNavigate(4),
                child: const Text('Open payroll'),
              ),
            ),
            const SizedBox(height: 10),
            if (stats.latestPayroll == null)
              const EmptyState(
                icon: Icons.payments_outlined,
                title: 'No payroll runs yet',
                message: 'Start a monthly run from the Payroll tab.',
              )
            else
              GlassCard(
                onTap: () => widget.onNavigate(4),
                child: Row(
                  children: [
                    const IconTile(
                      icon: Icons.account_balance_wallet_outlined,
                      color: AppColors.purple,
                      size: 40,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stats.latestPayroll!.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMain,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Fmt.currency(stats.latestPayroll!.totalNetPay),
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    StatusPill(status: stats.latestPayroll!.status),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats, required this.onNavigate});

  final DashboardStats stats;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.12,
      children: [
        StatCard(
          label: 'Total Employees',
          value: Fmt.number(stats.totalEmployees),
          icon: Icons.groups_2_outlined,
          accent: AppColors.sky,
          caption: 'Active workforce on record',
          onTap: () => onNavigate(1),
        ),
        StatCard(
          label: 'Present Today',
          value: Fmt.number(stats.presentToday),
          icon: Icons.task_alt_rounded,
          accent: AppColors.emerald,
          caption: stats.attendanceRateLabel,
          captionColor: AppColors.emerald,
          onTap: () => onNavigate(2),
        ),
        StatCard(
          label: 'Pending Leaves',
          value: Fmt.number(stats.pendingLeaves),
          icon: Icons.hourglass_bottom_rounded,
          accent: AppColors.amber,
          caption: 'Requires approval',
          captionColor: AppColors.amber,
          onTap: () => onNavigate(3),
        ),
        StatCard(
          label: 'Monthly Payroll',
          value: Fmt.currencyCompact(stats.monthlyPayroll),
          icon: Icons.payments_outlined,
          accent: AppColors.purple,
          caption: 'Current disbursement cycle',
          onTap: () => onNavigate(4),
        ),
      ],
    );
  }
}

class _AttendanceSnapshot extends StatelessWidget {
  const _AttendanceSnapshot({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Today’s attendance',
                  style: TextStyle(
                    color: AppColors.textMain,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(stats.attendanceRate * 100).toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: AppColors.emerald,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: stats.attendanceRate,
              minHeight: 8,
              backgroundColor: AppColors.slate800,
              valueColor: const AlwaysStoppedAnimation(AppColors.emerald),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniMetric(
                label: 'Present',
                value: Fmt.number(stats.presentToday),
                color: AppColors.emerald,
              ),
              _MiniMetric(
                label: 'Late',
                value: Fmt.number(stats.lateToday),
                color: AppColors.amber,
              ),
              _MiniMetric(
                label: 'Headcount',
                value: Fmt.number(stats.totalEmployees),
                color: AppColors.sky,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textMain,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onNavigate});

  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.fingerprint_rounded,
            label: 'Clock in',
            color: AppColors.emerald,
            onTap: () => onNavigate(2),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickAction(
            icon: Icons.event_available_outlined,
            label: 'Apply leave',
            color: AppColors.sky,
            onTap: () => onNavigate(3),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickAction(
            icon: Icons.person_add_alt_1_outlined,
            label: 'Add staff',
            color: AppColors.indigoLight,
            onTap: () => onNavigate(1),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textMain,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalRow extends StatelessWidget {
  const _ApprovalRow({required this.leave, required this.onTap});

  final LeaveApplication leave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          InitialsAvatar(name: leave.employeeName, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  leave.employeeName ?? 'Employee #${leave.employeeId}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${leave.leaveType ?? 'Leave'} · ${leave.daysLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusPill(status: leave.status, dense: true),
        ],
      ),
    );
  }
}
