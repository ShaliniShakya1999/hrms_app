import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/hrms_repository.dart';
import '../../models/employee.dart';
import '../../state/session.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/async_content.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/page_header.dart';
import '../../widgets/status_pill.dart';

/// Mobile counterpart of `frontend/pages/employees/index.vue`.
class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final _searchController = TextEditingController();
  late Future<PagedList<Employee>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<PagedList<Employee>> _load() =>
      context.read<HrmsRepository>().employees(search: _query);

  void _reload() => setState(() => _future = _load());

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {}
  }

  void _onSearchChanged(String value) {
    _query = value.trim();
    _reload();
  }

  Future<void> _openEmployeeForm({Employee? employee}) async {
    final saved = await showAppSheet<bool>(
      context: context,
      builder: (context) => _EmployeeFormSheet(employee: employee),
    );
    if (saved == true) _reload();
  }

  Future<void> _openEmployeeDetail(Employee employee) async {
    final changed = await showAppSheet<bool>(
      context: context,
      builder: (context) => _EmployeeDetailSheet(employee: employee),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.sky,
      backgroundColor: AppColors.surface,
      child: AsyncContent<PagedList<Employee>>(
        future: _future,
        onRetry: _reload,
        loadingLabel: 'Loading employee records from database…',
        builder: (context, page) {
          final items = page.items;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              PageHeader(
                title: 'Employee Directory',
                subtitle: 'Manage company workforce and organizational structure',
                actionLabel: '+ Add Employee',
                onAction: () => _openEmployeeForm(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search by name, email or ID…',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                          color: AppColors.textMuted,
                        ),
                ),
              ),
              const SizedBox(height: 14),
              SectionHeading(
                title: 'Workforce',
                count: page.total,
              ),
              const SizedBox(height: 10),
              if (items.isEmpty)
                EmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No employee records found',
                  message: _query.isEmpty
                      ? 'Add your first employee to populate the directory.'
                      : 'No matches for “$_query”.',
                  actionLabel: _query.isEmpty ? 'Add employee' : null,
                  onAction: _query.isEmpty ? () => _openEmployeeForm() : null,
                )
              else
                for (final employee in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _EmployeeRow(
                      employee: employee,
                      onTap: () => _openEmployeeDetail(employee),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _EmployeeRow extends StatelessWidget {
  const _EmployeeRow({required this.employee, required this.onTap});

  final Employee employee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          InitialsAvatar(name: employee.name, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  employee.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (employee.employeeCode != null)
                      _MetaChip(label: employee.employeeCode!),
                    if (employee.department != null)
                      _MetaChip(label: employee.department!),
                    if (employee.designation != null)
                      _MetaChip(label: employee.designation!),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusPill(status: employee.status, dense: true),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.slate800.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmployeeFormSheet extends StatefulWidget {
  const _EmployeeFormSheet({this.employee});

  final Employee? employee;

  @override
  State<_EmployeeFormSheet> createState() => _EmployeeFormSheetState();
}

class _EmployeeFormSheetState extends State<_EmployeeFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _joiningController;

  bool _submitting = false;
  String? _error;

  bool get _editing => widget.employee != null;

  @override
  void initState() {
    super.initState();
    final employee = widget.employee;
    _nameController = TextEditingController(text: employee?.name ?? '');
    _emailController = TextEditingController(text: employee?.email ?? '');
    _phoneController = TextEditingController(text: employee?.phone ?? '');
    _joiningController = TextEditingController(text: employee?.joiningDate ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _joiningController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    final repo = context.read<HrmsRepository>();
    final joining = _joiningController.text.trim();

    try {
      if (_editing) {
        await repo.updateEmployee(
          widget.employee!.id,
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          joiningDate: joining.isEmpty ? null : joining,
        );
      } else {
        await repo.createEmployee(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          joiningDate: joining.isEmpty ? null : joining,
        );
      }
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
    return Form(
      key: _formKey,
      child: SheetShell(
        title: _editing ? 'Edit employee' : 'Add employee',
        subtitle: 'Changes sync with the Laravel `/employees` API resource.',
        submitLabel: _editing ? 'Save changes' : 'Create employee',
        submitting: _submitting,
        errorText: _error,
        onSubmit: _submit,
        children: [
          const FieldLabel('Full name', topPadding: 0),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'Jane Smith',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
            ),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Name is required' : null,
          ),
          const FieldLabel('Email address'),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'jane.smith@company.com',
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 19),
            ),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) return 'Email is required';
              if (!text.contains('@')) return 'Enter a valid email';
              return null;
            },
          ),
          const FieldLabel('Phone'),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              hintText: '+91 98200 11223',
              prefixIcon: Icon(Icons.phone_outlined, size: 19),
            ),
          ),
          const FieldLabel('Joining date'),
          TextFormField(
            controller: _joiningController,
            decoration: const InputDecoration(
              hintText: '2026-01-15',
              prefixIcon: Icon(Icons.event_outlined, size: 19),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmployeeDetailSheet extends StatelessWidget {
  const _EmployeeDetailSheet({required this.employee});

  final Employee employee;

  Future<void> _edit(BuildContext context) async {
    final saved = await showAppSheet<bool>(
      context: context,
      builder: (context) => _EmployeeFormSheet(employee: employee),
    );
    if (saved == true && context.mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete employee?'),
        content: Text(
          'Remove ${employee.name} from the directory? This calls the '
          'DELETE /employees/{id} endpoint.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.rose),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<HrmsRepository>().deleteEmployee(employee.id);
      if (!context.mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();

    return SheetShell(
      title: employee.name,
      subtitle: employee.email,
      children: [
        Center(child: InitialsAvatar.brand(name: employee.name, size: 64)),
        const SizedBox(height: 18),
        DetailRow(
          label: 'Employee ID',
          value: employee.employeeCode ?? '—',
          icon: Icons.badge_outlined,
        ),
        DetailRow(
          label: 'Department',
          value: employee.department ?? 'N/A',
          icon: Icons.apartment_rounded,
        ),
        DetailRow(
          label: 'Designation',
          value: employee.designation ?? 'N/A',
          icon: Icons.work_outline_rounded,
        ),
        DetailRow(
          label: 'Branch',
          value: employee.branch ?? 'N/A',
          icon: Icons.location_on_outlined,
        ),
        DetailRow(
          label: 'Joining date',
          value: Fmt.date(employee.joiningDate),
          icon: Icons.event_outlined,
        ),
        DetailRow(
          label: 'Status',
          value: Fmt.titleCase(employee.status),
          valueColor: statusColor(employee.status),
          icon: Icons.circle_outlined,
        ),
        const SizedBox(height: 18),
        if (session.canManage) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _edit(context),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit employee'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _delete(context),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('Delete employee'),
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.rose),
            ),
          ),
        ],
      ],
    );
  }
}
