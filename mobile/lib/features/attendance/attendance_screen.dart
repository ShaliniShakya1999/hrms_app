import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/hrms_repository.dart';
import '../../models/attendance_record.dart';
import '../../state/session.dart';
import '../../widgets/async_content.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/page_header.dart';
import '../../widgets/status_pill.dart';

/// Mobile counterpart of `frontend/pages/attendance/index.vue` with the
/// employee clock-in/out flow from the original mobile app.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late Future<List<AttendanceRecord>> _future;
  bool _clocking = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<AttendanceRecord>> _load() {
    final session = context.read<Session>();
    final employeeId = session.linkedEmployee?.id;
    return context.read<HrmsRepository>().attendance(
          employeeId: employeeId,
          date: DateTime.now(),
          perPage: 50,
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

  AttendanceRecord? _openShift(List<AttendanceRecord> records) {
    for (final record in records) {
      if (record.isOpenShift) return record;
    }
    return null;
  }

  Future<void> _toggleClock(List<AttendanceRecord> records) async {
    final session = context.read<Session>();
    final repo = context.read<HrmsRepository>();
    final employee = session.linkedEmployee;

    if (employee == null) {
      _showSnack(
        'No employee profile is linked to this account. Sign in with an '
        'employee email or use Preview mode.',
        AppColors.amber,
      );
      return;
    }

    setState(() => _clocking = true);

    try {
      final openShift = _openShift(records);
      if (openShift != null) {
        await repo.clockOut(openShift.id);
        if (!mounted) return;
        _showSnack('Clocked out successfully', AppColors.emerald);
      } else {
        final position = await _resolvePosition();
        await repo.clockIn(
          employeeId: employee.id,
          latitude: position?.latitude,
          longitude: position?.longitude,
        );
        if (!mounted) return;
        _showSnack(
          position == null
              ? 'Clocked in (location unavailable)'
              : 'Clocked in successfully via GPS',
          AppColors.emerald,
        );
      }
      _reload();
    } on ApiException catch (error) {
      if (!mounted) return;
      _showSnack(error.message, AppColors.rose);
    } catch (error) {
      if (!mounted) return;
      _showSnack('$error', AppColors.rose);
    } finally {
      if (mounted) setState(() => _clocking = false);
    }
  }

  Future<Position?> _resolvePosition() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      return Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color.withValues(alpha: 0.92),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    final employee = session.linkedEmployee;
    final now = DateTime.now();

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.sky,
      backgroundColor: AppColors.surface,
      child: AsyncContent<List<AttendanceRecord>>(
        future: _future,
        onRetry: _reload,
        loadingLabel: 'Loading attendance records…',
        builder: (context, records) {
          final openShift = _openShift(records);
          final clockedIn = openShift != null;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              const PageHeader(
                title: 'Time & Attendance',
                subtitle:
                    'Track daily clock-ins, biometric logs, and geolocation entries',
              ),
              const SizedBox(height: 18),
              GlassCard(
                padding: const EdgeInsets.all(20),
                borderColor: clockedIn
                    ? AppColors.emerald.withValues(alpha: 0.24)
                    : AppColors.sky.withValues(alpha: 0.20),
                child: Column(
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (clockedIn ? AppColors.emerald : AppColors.sky)
                            .withValues(alpha: 0.12),
                        border: Border.all(
                          color: (clockedIn ? AppColors.emerald : AppColors.sky)
                              .withValues(alpha: 0.28),
                        ),
                      ),
                      child: Icon(
                        clockedIn
                            ? Icons.check_circle_outline_rounded
                            : Icons.access_time_rounded,
                        size: 38,
                        color: clockedIn ? AppColors.emerald : AppColors.sky,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      clockedIn ? 'CLOCKED IN' : 'READY TO CLOCK IN',
                      style: const TextStyle(
                        color: AppColors.textMain,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Fmt.weekdayHeadline(now),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.clock(now),
                      style: const TextStyle(
                        color: AppColors.sky,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      employee == null
                          ? 'No employee profile linked to this account'
                          : 'GPS location verification active',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textFaint,
                        fontSize: 11.5,
                      ),
                    ),
                    if (employee != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${employee.name} · ${employee.employeeCode ?? 'ID ${employee.id}'}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (openShift?.clockIn != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Since ${Fmt.time(openShift!.clockIn)}',
                        style: const TextStyle(
                          color: AppColors.emerald,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _clocking ? null : () => _toggleClock(records),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              clockedIn ? AppColors.rose : AppColors.emerald,
                        ),
                        child: _clocking
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(clockedIn ? 'CLOCK OUT NOW' : 'CLOCK IN NOW'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SectionHeading(title: 'Today’s log', count: records.length),
              const SizedBox(height: 10),
              if (records.isEmpty)
                const EmptyState(
                  icon: Icons.schedule_outlined,
                  title: 'No attendance records yet',
                  message: 'Clock in to create your first entry for today.',
                )
              else
                for (final record in records)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _AttendanceRow(record: record),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  record.employeeName ?? 'Employee #${record.employeeId}',
                  style: const TextStyle(
                    color: AppColors.textMain,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              StatusPill(status: record.status, dense: true),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _TimeCell(
                label: 'Date',
                value: Fmt.date(record.date),
                icon: Icons.calendar_today_outlined,
              ),
              _TimeCell(
                label: 'Clock in',
                value: Fmt.time(record.clockIn) ?? '—',
                icon: Icons.login_rounded,
                valueColor: AppColors.emerald,
              ),
              _TimeCell(
                label: 'Clock out',
                value: Fmt.time(record.clockOut) ?? '—',
                icon: Icons.logout_rounded,
                valueColor: AppColors.textMuted,
              ),
            ],
          ),
          if (record.lateMinutes > 0 || record.overtime > 0) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                if (record.lateMinutes > 0)
                  _Footnote(
                    icon: Icons.warning_amber_rounded,
                    label: '${Fmt.duration(record.lateMinutes)} late',
                    color: AppColors.amber,
                  ),
                if (record.overtime > 0)
                  _Footnote(
                    icon: Icons.bolt_rounded,
                    label: '${Fmt.duration(record.overtime)} overtime',
                    color: AppColors.sky,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TimeCell extends StatelessWidget {
  const _TimeCell({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: AppColors.textFaint),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(color: AppColors.textFaint, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.textMain,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Footnote extends StatelessWidget {
  const _Footnote({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
