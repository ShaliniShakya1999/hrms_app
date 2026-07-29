import '../core/json_utils.dart';

/// Mirrors `App\Http\Resources\v1\EmployeeResource`.
class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.email,
    this.employeeCode,
    this.phone,
    this.department,
    this.designation,
    this.branch,
    this.joiningDate,
    this.status = 'active',
  });

  final int id;
  final String name;
  final String email;

  /// The human-readable staff code (`employee_id` on the API).
  final String? employeeCode;
  final String? phone;
  final String? department;
  final String? designation;
  final String? branch;
  final String? joiningDate;
  final String status;

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
        id: Json.intValue(json['id']),
        name: Json.string(json['name'], fallback: 'Unnamed employee'),
        email: Json.string(json['email']),
        employeeCode: Json.optString(json['employee_id']),
        phone: Json.optString(json['phone']),
        department: Json.optString(json['department']),
        designation: Json.optString(json['designation']),
        branch: Json.optString(json['branch']),
        joiningDate: Json.optString(json['joining_date']),
        status: Json.string(json['status'], fallback: 'active').toLowerCase(),
      );

  bool get isActive => status == 'active';

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return [name, email, employeeCode, department, designation, branch]
        .whereType<String>()
        .any((field) => field.toLowerCase().contains(needle));
  }
}
