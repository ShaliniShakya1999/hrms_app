import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/hrms_repository.dart';
import '../../models/payroll_run.dart';
import '../../state/session.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/async_content.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/page_header.dart';
import '../../widgets/status_pill.dart';

/// Mobile counterpart of `frontend/pages/payroll/index.vue` with an extra
/// employee-facing payslips tab.
class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late Future<List<PayrollRun>> _runsFuture;
  late Future<List<PayslipSummary>> _payslipsFuture;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _runsFuture = context.read<HrmsRepository>().payrolls();
    _payslipsFuture = context.read<HrmsRepository>().payslips();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _reloadRuns() =>
      setState(() => _runsFuture = context.read<HrmsRepository>().payrolls());

  void _reloadPayslips() =>
      setState(() => _payslipsFuture = context.read<HrmsRepository>().payslips());

  Future<void> _refreshRuns() async {
    final future = context.read<HrmsRepository>().payrolls();
    setState(() => _runsFuture = future);
    try {
      await future;
    } catch (_) {}
  }

  Future<void> _refreshPayslips() async {
    final future = context.read<HrmsRepository>().payslips();
    setState(() => _payslipsFuture = future);
    try {
      await future;
    } catch (_) {}
  }

  Future<void> _openRunPayroll() async {
    final saved = await showAppSheet<bool>(
      context: context,
      builder: (context) => const _RunPayrollSheet(),
    );
    if (saved == true) _reloadRuns();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: PageHeader(
            title: 'Payroll & Payslips',
            subtitle: 'Process monthly salary distributions and download payslips',
            actionLabel: session.canManage ? '+ Run Payroll' : null,
            actionColor: AppColors.purple,
            onAction: session.canManage ? _openRunPayroll : null,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TabBar(
            controller: _tabs,
            tabs: const [
              Tab(text: 'Payroll runs'),
              Tab(text: 'My payslips'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _PayrollRunsTab(
                future: _runsFuture,
                onRetry: _reloadRuns,
                onRefresh: _refreshRuns,
              ),
              _PayslipsTab(
                future: _payslipsFuture,
                onRetry: _reloadPayslips,
                onRefresh: _refreshPayslips,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PayrollRunsTab extends StatelessWidget {
  const _PayrollRunsTab({
    required this.future,
    required this.onRetry,
    required this.onRefresh,
  });

  final Future<List<PayrollRun>> future;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.sky,
      backgroundColor: AppColors.surface,
      child: AsyncContent<List<PayrollRun>>(
        future: future,
        onRetry: onRetry,
        loadingLabel: 'Loading payroll runs…',
        builder: (context, runs) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              if (runs.isEmpty)
                const EmptyState(
                  icon: Icons.payments_outlined,
                  title: 'No payroll runs yet',
                  message: 'Create a monthly run to start processing salaries.',
                )
              else
                for (final run in runs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PayrollRunCard(run: run),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _PayrollRunCard extends StatelessWidget {
  const _PayrollRunCard({required this.run});

  final PayrollRun run;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: AppColors.purple.withValues(alpha: 0.18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconTile(
                icon: Icons.account_balance_wallet_outlined,
                color: AppColors.purple,
                size: 38,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      run.title,
                      style: const TextStyle(
                        color: AppColors.textMain,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.monthYear(run.month, run.year),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(status: run.status, dense: true),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  label: 'Total disbursement',
                  value: Fmt.currency(run.totalNetPay),
                  color: AppColors.emerald,
                ),
              ),
              Expanded(
                child: _Metric(
                  label: 'Payslips',
                  value: Fmt.number(run.payslipsCount),
                  color: AppColors.sky,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textFaint, fontSize: 10.5),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _PayslipsTab extends StatelessWidget {
  const _PayslipsTab({
    required this.future,
    required this.onRetry,
    required this.onRefresh,
  });

  final Future<List<PayslipSummary>> future;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.sky,
      backgroundColor: AppColors.surface,
      child: AsyncContent<List<PayslipSummary>>(
        future: future,
        onRetry: onRetry,
        loadingLabel: 'Loading payslips…',
        builder: (context, payslips) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              const InfoNote(
                message:
                    'Payslip PDFs are not exposed by the v1 API yet. Cards below '
                    'mirror the web payroll table and are labelled as preview data.',
              ),
              const SizedBox(height: 14),
              if (payslips.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No payslips available',
                  message: 'Processed payroll runs will surface payslips here.',
                )
              else
                for (final payslip in payslips)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PayslipCard(payslip: payslip),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _PayslipCard extends StatelessWidget {
  const _PayslipCard({required this.payslip});

  final PayslipSummary payslip;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  payslip.title,
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.picture_as_pdf_rounded, color: AppColors.rose, size: 22),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            payslip.period,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
          const SizedBox(height: 14),
          const Text(
            'Net salary disbursed',
            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 4),
          Text(
            Fmt.currency(payslip.netPay),
            style: const TextStyle(
              color: AppColors.emerald,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          if (payslip.gross != null || payslip.deductions != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (payslip.gross != null)
                  Expanded(
                    child: _Metric(
                      label: 'Gross',
                      value: Fmt.currency(payslip.gross),
                      color: AppColors.textMain,
                    ),
                  ),
                if (payslip.deductions != null)
                  Expanded(
                    child: _Metric(
                      label: 'Deductions',
                      value: Fmt.currency(payslip.deductions),
                      color: AppColors.amber,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'PDF download will be wired once the payslip endpoint ships.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Download PDF payslip'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RunPayrollSheet extends StatefulWidget {
  const _RunPayrollSheet();

  @override
  State<_RunPayrollSheet> createState() => _RunPayrollSheetState();
}

class _RunPayrollSheetState extends State<_RunPayrollSheet> {
  final _titleController = TextEditingController();
  late int _month;
  late int _year;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = now.month;
    _year = now.year;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await context.read<HrmsRepository>().createPayrollRun(
            month: _month,
            year: _year,
            title: _titleController.text.trim(),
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
      title: 'Run monthly payroll',
      subtitle: 'Creates a payroll run via POST /payrolls.',
      submitLabel: 'Create payroll run',
      submitColor: AppColors.purple,
      submitting: _submitting,
      errorText: _error,
      onSubmit: _submit,
      children: [
        const FieldLabel('Title', topPadding: 0),
        TextField(
          controller: _titleController,
          decoration: InputDecoration(
            hintText: '${Fmt.monthYear(_month, _year)} Monthly Payroll',
            prefixIcon: const Icon(Icons.title_rounded, size: 19),
          ),
        ),
        const FieldLabel('Month'),
        DropdownButtonFormField<int>(
          value: _month,
          dropdownColor: AppColors.surface,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.calendar_month_outlined, size: 19),
          ),
          items: [
            for (var month = 1; month <= 12; month++)
              DropdownMenuItem(
                value: month,
                child: Text(Fmt.monthYear(month, _year)),
              ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _month = value);
          },
        ),
        const FieldLabel('Year'),
        DropdownButtonFormField<int>(
          value: _year,
          dropdownColor: AppColors.surface,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.event_outlined, size: 19),
          ),
          items: [
            for (final year in [_year - 1, _year, _year + 1])
              DropdownMenuItem(value: year, child: Text('$year')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _year = value);
          },
        ),
      ],
    );
  }
}
