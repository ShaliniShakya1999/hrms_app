import 'leave_application.dart';
import 'payroll_run.dart';

/// Aggregate powering the dashboard, matching the four metric cards on the web
/// `pages/dashboard.vue`. The v1 API has no dashboard endpoint, so the values
/// are derived from the employees, attendance, leaves and payroll endpoints.
class DashboardStats {
  const DashboardStats({
    required this.totalEmployees,
    required this.presentToday,
    required this.pendingLeaves,
    required this.monthlyPayroll,
    this.onLeaveToday = 0,
    this.lateToday = 0,
    this.recentLeaves = const [],
    this.latestPayroll,
  });

  final int totalEmployees;
  final int presentToday;
  final int pendingLeaves;
  final num monthlyPayroll;
  final int onLeaveToday;
  final int lateToday;
  final List<LeaveApplication> recentLeaves;
  final PayrollRun? latestPayroll;

  double get attendanceRate {
    if (totalEmployees <= 0) return 0;
    return (presentToday / totalEmployees).clamp(0, 1).toDouble();
  }

  String get attendanceRateLabel =>
      '${(attendanceRate * 100).toStringAsFixed(1)}% Attendance Rate';
}
