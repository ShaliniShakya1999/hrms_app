import '../core/json_utils.dart';

/// Mirrors `App\Http\Resources\v1\AttendanceResource`.
class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    this.employeeName,
    this.date,
    this.clockIn,
    this.clockOut,
    this.status = 'present',
    this.lateMinutes = 0,
    this.earlyLeaving = 0,
    this.overtime = 0,
  });

  final int id;
  final int employeeId;
  final String? employeeName;
  final String? date;
  final String? clockIn;
  final String? clockOut;
  final String status;
  final int lateMinutes;
  final int earlyLeaving;
  final int overtime;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) => AttendanceRecord(
        id: Json.intValue(json['id']),
        employeeId: Json.intValue(json['employee_id']),
        employeeName: Json.optString(json['employee_name']),
        date: Json.optString(json['date']),
        clockIn: Json.optString(json['clock_in']),
        clockOut: Json.optString(json['clock_out']),
        status: Json.string(json['status'], fallback: 'present').toLowerCase(),
        lateMinutes: Json.intValue(json['late_minutes']),
        earlyLeaving: Json.intValue(json['early_leaving']),
        overtime: Json.intValue(json['overtime']),
      );

  bool get isOpenShift => clockIn != null && clockOut == null;
  bool get isPresent => status == 'present' || status == 'late';
  bool get isLate => status == 'late' || lateMinutes > 0;
}
