import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/hrms_repository.dart';
import '../../models/leave_application.dart';
import '../../state/session.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/async_content.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/page_header.dart';
import '../../widgets/status_pill.dart';

/// Mobile counterpart of `frontend/pages/leaves/index.vue`.
class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  late Future<_LeaveBundle> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_LeaveBundle> _load() async {
    final repo = context.read<HrmsRepository>();
    final session = context.read<Session>();
    final employeeId = session.linkedEmployee?.id;

    final results = await Future.wait([
      repo.leaveBalances(),
      repo.leaves(employeeId: employeeId, perPage: 50),
    ]);

    return _LeaveBundle(
      balances: results[0] as List<LeaveBalance>,
      leaves: results[1] as List<LeaveApplication>,
    );
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {}
  }

  Future<void> _openApplySheet() async {
    final saved = await showAppSheet<bool>(
      context: context,
      builder: (context) => const _ApplyLeaveSheet(),
    );
    if (saved == true) _reload();
  }

  Future<void> _openLeaveDetail(LeaveApplication leave) async {
    final changed = await showAppSheet<bool>(
      context: context,
      builder: (context) => _LeaveDetailSheet(leave: leave),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.sky,
      backgroundColor: AppColors.surface,
      child: AsyncContent<_LeaveBundle>(
        future: _future,
        onRetry: _reload,
        loadingLabel: 'Loading leave applications…',
        builder: (context, bundle) {
          final pending = bundle.leaves.where((leave) => leave.isPending).length;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              PageHeader(
                title: 'Leave Management',
                subtitle: 'Review leave applications, quotas, and approvals',
                actionLabel: '+ Apply Leave',
                onAction: _openApplySheet,
              ),
              const SizedBox(height: 18),
              _BalanceCarousel(balances: bundle.balances),
              const SizedBox(height: 22),
              SectionHeading(
                title: 'Recent applications',
                count: bundle.leaves.length,
                trailing: pending > 0
                    ? StatusPill(
                        status: 'pending',
                        label: '$pending pending',
                        dense: true,
                      )
                    : null,
              ),
              const SizedBox(height: 10),
              if (bundle.leaves.isEmpty)
                EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: 'No leave applications yet',
                  message: 'Submit a request and it will appear here for review.',
                  actionLabel: 'Apply leave',
                  onAction: _openApplySheet,
                )
              else
                for (final leave in bundle.leaves)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _LeaveRow(
                      leave: leave,
                      onTap: () => _openLeaveDetail(leave),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _LeaveBundle {
  const _LeaveBundle({required this.balances, required this.leaves});

  final List<LeaveBalance> balances;
  final List<LeaveApplication> leaves;
}

class _BalanceCarousel extends StatelessWidget {
  const _BalanceCarousel({required this.balances});

  final List<LeaveBalance> balances;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: balances.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final balance = balances[index];
          return SizedBox(
            width: 220,
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              borderColor: AppColors.sky.withValues(alpha: 0.18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          balance.leaveType,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.pie_chart_outline_rounded,
                        color: AppColors.sky,
                        size: 22,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    '${balance.remaining.toStringAsFixed(0)} / ${balance.entitled.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.textMain,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Days remaining',
                    style: TextStyle(color: AppColors.textFaint, fontSize: 11),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: balance.progress,
                      minHeight: 5,
                      backgroundColor: AppColors.slate800,
                      valueColor: const AlwaysStoppedAnimation(AppColors.sky),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LeaveRow extends StatelessWidget {
  const _LeaveRow({required this.leave, required this.onTap});

  final LeaveApplication leave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          InitialsAvatar(name: leave.employeeName, size: 40),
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
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  Fmt.dateRange(leave.startDate, leave.endDate),
                  style: const TextStyle(color: AppColors.textFaint, fontSize: 11),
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

class _ApplyLeaveSheet extends StatefulWidget {
  const _ApplyLeaveSheet();

  @override
  State<_ApplyLeaveSheet> createState() => _ApplyLeaveSheetState();
}

class _ApplyLeaveSheetState extends State<_ApplyLeaveSheet> {
  final _reasonController = TextEditingController();
  LeaveTypeOption _type = LeaveTypeOption.defaults.first;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final session = context.read<Session>();
    final employee = session.linkedEmployee;
    if (employee == null) {
      setState(() => _error = 'No employee profile is linked to this account.');
      return;
    }
    if (_startDate == null || _endDate == null) {
      setState(() => _error = 'Select both start and end dates.');
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      setState(() => _error = 'End date must be on or after the start date.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await context.read<HrmsRepository>().applyLeave(
            employeeId: employee.id,
            leaveTypeId: _type.id,
            startDate: _startDate!,
            endDate: _endDate!,
            reason: _reasonController.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SheetShell(
      title: 'Apply for leave',
      subtitle: 'Submits to POST /leaves on the Laravel API.',
      submitLabel: 'Submit application',
      submitting: _submitting,
      errorText: _error,
      onSubmit: _submit,
      children: [
        const FieldLabel('Leave type', topPadding: 0),
        DropdownButtonFormField<LeaveTypeOption>(
          value: _type,
          dropdownColor: AppColors.surface,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.category_outlined, size: 19),
          ),
          items: [
            for (final option in LeaveTypeOption.defaults)
              DropdownMenuItem(value: option, child: Text(option.title)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _type = value);
          },
        ),
        const FieldLabel('Start date'),
        DateField(
          value: _startDate,
          onChanged: (value) => setState(() => _startDate = value),
        ),
        const FieldLabel('End date'),
        DateField(
          value: _endDate,
          firstDate: _startDate,
          onChanged: (value) => setState(() => _endDate = value),
        ),
        const FieldLabel('Reason'),
        TextField(
          controller: _reasonController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Optional note for your manager…',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}

class _LeaveDetailSheet extends StatelessWidget {
  const _LeaveDetailSheet({required this.leave});

  final LeaveApplication leave;

  Future<void> _approve(BuildContext context) async {
    try {
      await context.read<HrmsRepository>().approveLeave(leave.id);
      if (!context.mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  Future<void> _reject(BuildContext context) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject leave?'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Reason for rejection',
            hintText: 'Explain why this request is being declined',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.rose),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      controller.dispose();
      return;
    }

    try {
      await context
          .read<HrmsRepository>()
          .rejectLeave(leave.id, controller.text.trim());
      if (!context.mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();

    return SheetShell(
      title: leave.leaveType ?? 'Leave application',
      subtitle: leave.employeeName ?? 'Employee #${leave.employeeId}',
      children: [
        Center(child: StatusPill(status: leave.status)),
        const SizedBox(height: 18),
        DetailRow(
          label: 'Dates',
          value: Fmt.dateRange(leave.startDate, leave.endDate),
          icon: Icons.date_range_rounded,
        ),
        DetailRow(
          label: 'Duration',
          value: leave.daysLabel,
          icon: Icons.timelapse_rounded,
        ),
        DetailRow(
          label: 'Applied on',
          value: Fmt.date(leave.appliedOn),
          icon: Icons.event_note_outlined,
        ),
        if (leave.reason != null && leave.reason!.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'Reason',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            leave.reason!,
            style: const TextStyle(
              color: AppColors.textMain,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
        if (session.canManage && leave.isPending) ...[
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _approve(context),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.emerald),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Approve leave'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _reject(context),
              icon: const Icon(Icons.close_rounded, size: 18),
              label: const Text('Reject leave'),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.rose),
            ),
          ),
        ],
      ],
    );
  }
}
