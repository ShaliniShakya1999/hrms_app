import '../core/json_utils.dart';

/// Mirrors `App\Http\Resources\v1\LeaveResource`.
class LeaveApplication {
  const LeaveApplication({
    required this.id,
    required this.employeeId,
    this.employeeName,
    this.leaveType,
    this.startDate,
    this.endDate,
    this.totalDays = 0,
    this.reason,
    this.status = 'pending',
    this.appliedOn,
  });

  final int id;
  final int employeeId;
  final String? employeeName;
  final String? leaveType;
  final String? startDate;
  final String? endDate;
  final num totalDays;
  final String? reason;
  final String status;
  final String? appliedOn;

  factory LeaveApplication.fromJson(Map<String, dynamic> json) => LeaveApplication(
        id: Json.intValue(json['id']),
        employeeId: Json.intValue(json['employee_id']),
        employeeName: Json.optString(json['employee_name']),
        leaveType: Json.optString(json['leave_type']),
        startDate: Json.optString(json['start_date']),
        endDate: Json.optString(json['end_date']),
        totalDays: Json.doubleValue(json['total_days']),
        reason: Json.optString(json['reason']),
        status: Json.string(json['status'], fallback: 'pending').toLowerCase(),
        appliedOn: Json.optString(json['applied_on']),
      );

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  String get daysLabel {
    final value = totalDays;
    final rounded = value == value.roundToDouble() ? value.round() : value;
    return '$rounded ${value == 1 ? 'Day' : 'Days'}';
  }
}

/// Leave type option used by the apply-leave form. The v1 API does not expose a
/// leave-type endpoint yet, so the identifiers come from the backend seeders.
class LeaveTypeOption {
  const LeaveTypeOption(this.id, this.title);

  final int id;
  final String title;

  static const List<LeaveTypeOption> defaults = [
    LeaveTypeOption(1, 'Casual Leave'),
    LeaveTypeOption(2, 'Sick Leave'),
    LeaveTypeOption(3, 'Earned Leave'),
    LeaveTypeOption(4, 'Maternity Leave'),
    LeaveTypeOption(5, 'Unpaid Leave'),
  ];
}

/// Leave balance shown on the leaves screen.
class LeaveBalance {
  const LeaveBalance({
    required this.leaveType,
    required this.used,
    required this.entitled,
  });

  final String leaveType;
  final num used;
  final num entitled;

  num get remaining => (entitled - used).clamp(0, entitled);

  double get progress => entitled <= 0 ? 0 : (used / entitled).clamp(0, 1).toDouble();
}
