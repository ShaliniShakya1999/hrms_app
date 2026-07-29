import '../core/api_client.dart';
import '../core/formatters.dart';
import '../core/json_utils.dart';
import '../models/app_user.dart';
import '../models/attendance_record.dart';
import '../models/dashboard_stats.dart';
import '../models/employee.dart';
import '../models/leave_application.dart';
import '../models/payroll_run.dart';
import 'demo_data.dart';

/// A page of records plus the server-reported total from `meta.total`.
class PagedList<T> {
  const PagedList({required this.items, required this.total});

  final List<T> items;
  final int total;

  bool get isEmpty => items.isEmpty;
}

/// Result of a successful sign-in.
class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;
}

/// Single entry point for every HRMS API call, mirroring the endpoints declared
/// in `backend/routes/api.php`.
///
/// When [demoMode] is on, requests are served from [DemoData] instead so the
/// full UI can be explored without a reachable backend.
class HrmsRepository {
  HrmsRepository(this.api);

  final ApiClient api;

  bool demoMode = false;

  List<Employee>? _demoEmployees;
  List<AttendanceRecord>? _demoAttendance;
  List<LeaveApplication>? _demoLeaves;
  List<PayrollRun>? _demoPayrolls;

  List<Employee> get _employeesStore => _demoEmployees ??= [...DemoData.employees];
  List<AttendanceRecord> get _attendanceStore => _demoAttendance ??= DemoData.attendance();
  List<LeaveApplication> get _leavesStore => _demoLeaves ??= DemoData.leaves();
  List<PayrollRun> get _payrollStore => _demoPayrolls ??= DemoData.payrolls();

  void resetDemoState() {
    _demoEmployees = null;
    _demoAttendance = null;
    _demoLeaves = null;
    _demoPayrolls = null;
  }

  // ---------------------------------------------------------------- auth

  Future<AuthSession> login({
    required String email,
    required String password,
    String deviceName = 'hrms-mobile',
  }) async {
    final payload = await api.post('/auth/login', {
      'email': email,
      'password': password,
      'device_name': deviceName,
    });

    final token = Json.optString(payload['token']);
    if (token == null) {
      throw ApiException('The server did not return an access token.');
    }

    return AuthSession(
      token: token,
      user: AppUser.fromJson(Json.map(payload['user'])),
    );
  }

  Future<AppUser> me() async {
    if (demoMode) return DemoData.user;
    final payload = await api.get('/auth/me');
    return AppUser.fromJson(Json.map(payload['user']));
  }

  Future<void> logout() async {
    if (demoMode) return;
    await api.post('/auth/logout');
  }

  // ----------------------------------------------------------- employees

  Future<PagedList<Employee>> employees({String? search, int perPage = 50}) async {
    if (demoMode) {
      final filtered = _employeesStore
          .where((employee) => employee.matches(search ?? ''))
          .toList();
      return PagedList(items: filtered, total: filtered.length);
    }

    final payload = await api.get('/employees', query: {
      'search': search,
      'per_page': perPage,
    });

    final items = Json.list(payload).map(Employee.fromJson).toList();
    return PagedList(items: items, total: Json.total(payload) ?? items.length);
  }

  Future<Employee> createEmployee({
    required String name,
    required String email,
    String? phone,
    int? departmentId,
    int? designationId,
    int? branchId,
    String? joiningDate,
  }) async {
    if (demoMode) {
      final created = Employee(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        name: name,
        email: email,
        employeeCode: 'EMP-${1000 + _employeesStore.length + 1}',
        phone: phone,
        joiningDate: joiningDate,
      );
      _employeesStore.insert(0, created);
      return created;
    }

    final payload = await api.post('/employees', {
      'name': name,
      'email': email,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      if (departmentId != null) 'department_id': departmentId,
      if (designationId != null) 'designation_id': designationId,
      if (branchId != null) 'branch_id': branchId,
      if (joiningDate != null && joiningDate.isNotEmpty) 'joining_date': joiningDate,
    });

    return Employee.fromJson(Json.map(payload['employee']));
  }

  Future<Employee> updateEmployee(
    int id, {
    String? name,
    String? email,
    String? phone,
    String? joiningDate,
  }) async {
    if (demoMode) {
      final index = _employeesStore.indexWhere((employee) => employee.id == id);
      if (index == -1) throw ApiException('Employee not found.');
      final current = _employeesStore[index];
      final updated = Employee(
        id: current.id,
        name: name ?? current.name,
        email: email ?? current.email,
        employeeCode: current.employeeCode,
        phone: phone ?? current.phone,
        department: current.department,
        designation: current.designation,
        branch: current.branch,
        joiningDate: joiningDate ?? current.joiningDate,
        status: current.status,
      );
      _employeesStore[index] = updated;
      return updated;
    }

    final payload = await api.put('/employees/$id', {
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (joiningDate != null && joiningDate.isNotEmpty) 'joining_date': joiningDate,
    });

    return Employee.fromJson(Json.map(payload['employee']));
  }

  Future<void> deleteEmployee(int id) async {
    if (demoMode) {
      _employeesStore.removeWhere((employee) => employee.id == id);
      return;
    }
    await api.delete('/employees/$id');
  }

  /// Finds the employee record linked to the signed-in user by email so that
  /// endpoints requiring `employee_id` (clock-in, leave apply) can be used.
  Future<Employee?> employeeForUser(AppUser user) async {
    final page = await employees(search: user.email, perPage: 25);
    final needle = user.email.toLowerCase();

    for (final employee in page.items) {
      if (employee.email.toLowerCase() == needle) return employee;
    }
    for (final employee in page.items) {
      if (employee.name.toLowerCase() == user.name.toLowerCase()) return employee;
    }
    return null;
  }

  // ---------------------------------------------------------- attendance

  Future<List<AttendanceRecord>> attendance({
    int? employeeId,
    DateTime? date,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    int perPage = 50,
  }) async {
    if (demoMode) {
      return _attendanceStore.where((record) {
        if (employeeId != null && record.employeeId != employeeId) return false;
        if (date != null && record.date != Fmt.isoDate(date)) return false;
        if (status != null && status.isNotEmpty && record.status != status) return false;
        return true;
      }).toList();
    }

    final payload = await api.get('/attendance', query: {
      'employee_id': employeeId,
      'date': date == null ? null : Fmt.isoDate(date),
      'start_date': startDate == null ? null : Fmt.isoDate(startDate),
      'end_date': endDate == null ? null : Fmt.isoDate(endDate),
      'status': status,
      'per_page': perPage,
    });

    return Json.list(payload).map(AttendanceRecord.fromJson).toList();
  }

  Future<AttendanceRecord> clockIn({
    required int employeeId,
    double? latitude,
    double? longitude,
  }) async {
    if (demoMode) {
      final record = AttendanceRecord(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        employeeId: employeeId,
        employeeName: DemoData.user.name,
        date: Fmt.isoDate(DateTime.now()),
        clockIn: Fmt.isoDateTime(DateTime.now()).split(' ').last,
        status: 'present',
      );
      _attendanceStore.insert(0, record);
      return record;
    }

    final payload = await api.post('/attendance/clock-in', {
      'employee_id': employeeId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    });

    return AttendanceRecord.fromJson(Json.map(payload['attendance']));
  }

  Future<AttendanceRecord> clockOut(int attendanceId) async {
    if (demoMode) {
      final index = _attendanceStore.indexWhere((record) => record.id == attendanceId);
      if (index == -1) throw ApiException('No open shift found to clock out.');
      final current = _attendanceStore[index];
      final updated = AttendanceRecord(
        id: current.id,
        employeeId: current.employeeId,
        employeeName: current.employeeName,
        date: current.date,
        clockIn: current.clockIn,
        clockOut: Fmt.isoDateTime(DateTime.now()).split(' ').last,
        status: current.status,
        lateMinutes: current.lateMinutes,
        earlyLeaving: current.earlyLeaving,
        overtime: current.overtime,
      );
      _attendanceStore[index] = updated;
      return updated;
    }

    final payload = await api.post('/attendance/$attendanceId/clock-out');
    return AttendanceRecord.fromJson(Json.map(payload['attendance']));
  }

  // -------------------------------------------------------------- leaves

  Future<List<LeaveApplication>> leaves({
    int? employeeId,
    String? status,
    int perPage = 50,
  }) async {
    if (demoMode) {
      return _leavesStore.where((leave) {
        if (employeeId != null && leave.employeeId != employeeId) return false;
        if (status != null && status.isNotEmpty && leave.status != status) return false;
        return true;
      }).toList();
    }

    final payload = await api.get('/leaves', query: {
      'employee_id': employeeId,
      'status': status,
      'per_page': perPage,
    });

    return Json.list(payload).map(LeaveApplication.fromJson).toList();
  }

  Future<LeaveApplication> applyLeave({
    required int employeeId,
    required int leaveTypeId,
    required DateTime startDate,
    required DateTime endDate,
    String? reason,
  }) async {
    if (demoMode) {
      final type = LeaveTypeOption.defaults
          .firstWhere((option) => option.id == leaveTypeId,
              orElse: () => LeaveTypeOption.defaults.first)
          .title;
      final leave = LeaveApplication(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        employeeId: employeeId,
        employeeName: DemoData.user.name,
        leaveType: type,
        startDate: Fmt.isoDate(startDate),
        endDate: Fmt.isoDate(endDate),
        totalDays: endDate.difference(startDate).inDays + 1,
        reason: reason,
        status: 'pending',
        appliedOn: Fmt.isoDate(DateTime.now()),
      );
      _leavesStore.insert(0, leave);
      return leave;
    }

    final payload = await api.post('/leaves', {
      'employee_id': employeeId,
      'leave_type_id': leaveTypeId,
      'start_date': Fmt.isoDate(startDate),
      'end_date': Fmt.isoDate(endDate),
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });

    return LeaveApplication.fromJson(Json.map(payload['leave']));
  }

  Future<LeaveApplication> approveLeave(int id) async {
    if (demoMode) return _updateDemoLeaveStatus(id, 'approved');
    final payload = await api.post('/leaves/$id/approve');
    return LeaveApplication.fromJson(Json.map(payload['leave']));
  }

  Future<LeaveApplication> rejectLeave(int id, String reason) async {
    if (demoMode) return _updateDemoLeaveStatus(id, 'rejected', reason: reason);
    final payload = await api.post('/leaves/$id/reject', {'reason': reason});
    return LeaveApplication.fromJson(Json.map(payload['leave']));
  }

  LeaveApplication _updateDemoLeaveStatus(int id, String status, {String? reason}) {
    final index = _leavesStore.indexWhere((leave) => leave.id == id);
    if (index == -1) throw ApiException('Leave application not found.');
    final current = _leavesStore[index];
    final updated = LeaveApplication(
      id: current.id,
      employeeId: current.employeeId,
      employeeName: current.employeeName,
      leaveType: current.leaveType,
      startDate: current.startDate,
      endDate: current.endDate,
      totalDays: current.totalDays,
      reason: reason ?? current.reason,
      status: status,
      appliedOn: current.appliedOn,
    );
    _leavesStore[index] = updated;
    return updated;
  }

  Future<List<LeaveBalance>> leaveBalances() async => DemoData.balances;

  // ------------------------------------------------------------- payroll

  Future<List<PayrollRun>> payrolls({String? status, int? month, int? year}) async {
    if (demoMode) {
      return _payrollStore.where((run) {
        if (status != null && status.isNotEmpty && run.status != status) return false;
        if (month != null && run.month != month) return false;
        if (year != null && run.year != year) return false;
        return true;
      }).toList();
    }

    final payload = await api.get('/payrolls', query: {
      'status': status,
      'month': month,
      'year': year,
    });

    return Json.list(payload).map(PayrollRun.fromJson).toList();
  }

  Future<PayrollRun> createPayrollRun({
    required int month,
    required int year,
    String? title,
  }) async {
    if (demoMode) {
      final run = PayrollRun(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        title: title?.isNotEmpty == true
            ? title!
            : '${Fmt.monthYear(month, year)} Monthly Payroll',
        month: month,
        year: year,
        status: 'processing',
        totalNetPay: 0,
        createdAt: Fmt.isoDateTime(DateTime.now()),
      );
      _payrollStore.insert(0, run);
      return run;
    }

    final payload = await api.post('/payrolls', {
      'month': month,
      'year': year,
      if (title != null && title.isNotEmpty) 'title': title,
    });

    return PayrollRun.fromJson(Json.map(payload['payroll']));
  }

  /// Payslips are not exposed by the v1 API yet, so the screen renders a local
  /// preview and labels it as such.
  Future<List<PayslipSummary>> payslips() async => DemoData.payslips();

  // ----------------------------------------------------------- dashboard

  Future<DashboardStats> dashboard() async {
    if (demoMode) return DemoData.dashboard();

    final today = DateTime.now();
    final errors = <Object>[];

    Future<T?> attempt<T>(Future<T> Function() action) async {
      try {
        return await action();
      } catch (error) {
        errors.add(error);
        return null;
      }
    }

    final results = await Future.wait([
      attempt(() => employees(perPage: 1)),
      attempt(() => attendance(date: today, perPage: 200)),
      attempt(() => leaves(status: 'pending', perPage: 200)),
      attempt(() => payrolls()),
    ]);

    if (errors.length == results.length) {
      throw errors.first;
    }

    final employeePage = results[0] as PagedList<Employee>?;
    final todayAttendance = (results[1] as List<AttendanceRecord>?) ?? const [];
    final pendingLeaves = (results[2] as List<LeaveApplication>?) ?? const [];
    final payrollRuns = (results[3] as List<PayrollRun>?) ?? const [];

    final latestPayroll = payrollRuns.isEmpty ? null : payrollRuns.first;

    return DashboardStats(
      totalEmployees: employeePage?.total ?? 0,
      presentToday: todayAttendance.where((record) => record.isPresent).length,
      pendingLeaves: pendingLeaves.length,
      monthlyPayroll: latestPayroll?.totalNetPay ?? 0,
      lateToday: todayAttendance.where((record) => record.isLate).length,
      onLeaveToday: pendingLeaves.where((leave) => leave.isApproved).length,
      recentLeaves: pendingLeaves.take(5).toList(),
      latestPayroll: latestPayroll,
    );
  }
}
