import '../core/formatters.dart';
import '../models/app_user.dart';
import '../models/attendance_record.dart';
import '../models/dashboard_stats.dart';
import '../models/employee.dart';
import '../models/leave_application.dart';
import '../models/payroll_run.dart';

/// Sample records used by the "Preview UI" mode so every screen can be
/// reviewed without a running Laravel backend. Values match the placeholder
/// figures on the web dashboard.
class DemoData {
  const DemoData._();

  static const AppUser user = AppUser(
    id: 1,
    name: 'Admin User',
    email: 'admin@hrms.com',
    type: 'company',
  );

  static const List<Employee> employees = [
    Employee(
      id: 1,
      name: 'John Doe',
      email: 'john.doe@hrms.com',
      employeeCode: 'EMP-1001',
      phone: '+91 98200 11223',
      department: 'Engineering',
      designation: 'Senior Backend Engineer',
      branch: 'Mumbai HQ',
      joiningDate: '2021-03-15',
    ),
    Employee(
      id: 2,
      name: 'Jane Smith',
      email: 'jane.smith@hrms.com',
      employeeCode: 'EMP-1002',
      phone: '+91 98200 44556',
      department: 'Human Resources',
      designation: 'HR Business Partner',
      branch: 'Mumbai HQ',
      joiningDate: '2020-07-01',
    ),
    Employee(
      id: 3,
      name: 'Rahul Verma',
      email: 'rahul.verma@hrms.com',
      employeeCode: 'EMP-1003',
      phone: '+91 98200 77889',
      department: 'Finance',
      designation: 'Payroll Specialist',
      branch: 'Pune Branch',
      joiningDate: '2022-01-10',
    ),
    Employee(
      id: 4,
      name: 'Ananya Iyer',
      email: 'ananya.iyer@hrms.com',
      employeeCode: 'EMP-1004',
      phone: '+91 98200 33221',
      department: 'Design',
      designation: 'Product Designer',
      branch: 'Bengaluru Branch',
      joiningDate: '2023-05-22',
    ),
    Employee(
      id: 5,
      name: 'Mohammed Farhan',
      email: 'farhan@hrms.com',
      employeeCode: 'EMP-1005',
      phone: '+91 98200 66554',
      department: 'Sales',
      designation: 'Regional Sales Lead',
      branch: 'Delhi Branch',
      joiningDate: '2019-11-04',
      status: 'inactive',
    ),
    Employee(
      id: 6,
      name: 'Priya Nair',
      email: 'priya.nair@hrms.com',
      employeeCode: 'EMP-1006',
      phone: '+91 98200 99001',
      department: 'Engineering',
      designation: 'QA Automation Engineer',
      branch: 'Bengaluru Branch',
      joiningDate: '2022-09-19',
    ),
  ];

  static List<AttendanceRecord> attendance() {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final dayBefore = today.subtract(const Duration(days: 2));

    return [
      AttendanceRecord(
        id: 501,
        employeeId: 1,
        employeeName: 'John Doe',
        date: Fmt.isoDate(today),
        clockIn: '09:02:00',
        status: 'present',
        lateMinutes: 2,
      ),
      AttendanceRecord(
        id: 502,
        employeeId: 2,
        employeeName: 'Jane Smith',
        date: Fmt.isoDate(today),
        clockIn: '08:54:00',
        clockOut: '18:05:00',
        status: 'present',
      ),
      AttendanceRecord(
        id: 503,
        employeeId: 4,
        employeeName: 'Ananya Iyer',
        date: Fmt.isoDate(today),
        clockIn: '10:21:00',
        clockOut: '19:12:00',
        status: 'late',
        lateMinutes: 81,
        overtime: 42,
      ),
      AttendanceRecord(
        id: 504,
        employeeId: 1,
        employeeName: 'John Doe',
        date: Fmt.isoDate(yesterday),
        clockIn: '09:00:00',
        clockOut: '18:30:00',
        status: 'present',
        overtime: 30,
      ),
      AttendanceRecord(
        id: 505,
        employeeId: 6,
        employeeName: 'Priya Nair',
        date: Fmt.isoDate(yesterday),
        status: 'absent',
      ),
      AttendanceRecord(
        id: 506,
        employeeId: 3,
        employeeName: 'Rahul Verma',
        date: Fmt.isoDate(dayBefore),
        clockIn: '09:12:00',
        clockOut: '17:48:00',
        status: 'present',
        earlyLeaving: 12,
      ),
    ];
  }

  static List<LeaveApplication> leaves() {
    final today = DateTime.now();
    return [
      LeaveApplication(
        id: 901,
        employeeId: 2,
        employeeName: 'Jane Smith',
        leaveType: 'Casual Leave',
        startDate: Fmt.isoDate(today.add(const Duration(days: 3))),
        endDate: Fmt.isoDate(today.add(const Duration(days: 5))),
        totalDays: 3,
        reason: 'Family function out of town.',
        status: 'pending',
        appliedOn: Fmt.isoDate(today.subtract(const Duration(days: 1))),
      ),
      LeaveApplication(
        id: 902,
        employeeId: 1,
        employeeName: 'John Doe',
        leaveType: 'Sick Leave',
        startDate: Fmt.isoDate(today.subtract(const Duration(days: 1))),
        endDate: Fmt.isoDate(today),
        totalDays: 2,
        reason: 'Viral fever, doctor advised rest.',
        status: 'approved',
        appliedOn: Fmt.isoDate(today.subtract(const Duration(days: 2))),
      ),
      LeaveApplication(
        id: 903,
        employeeId: 4,
        employeeName: 'Ananya Iyer',
        leaveType: 'Earned Leave',
        startDate: Fmt.isoDate(today.add(const Duration(days: 12))),
        endDate: Fmt.isoDate(today.add(const Duration(days: 16))),
        totalDays: 5,
        reason: 'Annual vacation.',
        status: 'pending',
        appliedOn: Fmt.isoDate(today),
      ),
      LeaveApplication(
        id: 904,
        employeeId: 6,
        employeeName: 'Priya Nair',
        leaveType: 'Unpaid Leave',
        startDate: Fmt.isoDate(today.subtract(const Duration(days: 9))),
        endDate: Fmt.isoDate(today.subtract(const Duration(days: 8))),
        totalDays: 2,
        reason: 'Personal work.',
        status: 'rejected',
        appliedOn: Fmt.isoDate(today.subtract(const Duration(days: 12))),
      ),
    ];
  }

  static const List<LeaveBalance> balances = [
    LeaveBalance(leaveType: 'Casual Leave', used: 3, entitled: 15),
    LeaveBalance(leaveType: 'Sick Leave', used: 4, entitled: 12),
    LeaveBalance(leaveType: 'Earned Leave', used: 6, entitled: 24),
  ];

  static List<PayrollRun> payrolls() {
    final now = DateTime.now();
    final previous = DateTime(now.year, now.month - 1, 1);
    final beforeThat = DateTime(now.year, now.month - 2, 1);

    return [
      PayrollRun(
        id: 301,
        title: '${Fmt.monthYear(now.month, now.year)} Monthly Payroll',
        month: now.month,
        year: now.year,
        status: 'processing',
        totalNetPay: 384500,
        payslipsCount: 1248,
        createdAt: Fmt.isoDateTime(DateTime(now.year, now.month, 1, 9, 30)),
      ),
      PayrollRun(
        id: 302,
        title: '${Fmt.monthYear(previous.month, previous.year)} Monthly Payroll',
        month: previous.month,
        year: previous.year,
        status: 'completed',
        totalNetPay: 379820,
        payslipsCount: 1236,
        createdAt: Fmt.isoDateTime(DateTime(previous.year, previous.month, 1, 9, 30)),
      ),
      PayrollRun(
        id: 303,
        title: '${Fmt.monthYear(beforeThat.month, beforeThat.year)} Monthly Payroll',
        month: beforeThat.month,
        year: beforeThat.year,
        status: 'completed',
        totalNetPay: 371140,
        payslipsCount: 1221,
        createdAt: Fmt.isoDateTime(DateTime(beforeThat.year, beforeThat.month, 1, 9, 30)),
      ),
    ];
  }

  static List<PayslipSummary> payslips() {
    final now = DateTime.now();
    return [
      for (var offset = 0; offset < 4; offset++)
        _payslipFor(DateTime(now.year, now.month - offset, 1), offset),
    ];
  }

  static PayslipSummary _payslipFor(DateTime period, int offset) {
    const baseGross = 5600.0;
    final gross = baseGross - (offset * 40);
    const deductions = 1100.0;
    return PayslipSummary(
      title: '${Fmt.monthYear(period.month, period.year)} Payslip',
      period: Fmt.monthYear(period.month, period.year),
      netPay: gross - deductions,
      gross: gross,
      deductions: deductions,
      status: offset == 0 ? 'processing' : 'paid',
    );
  }

  static DashboardStats dashboard() {
    final allLeaves = leaves();
    return DashboardStats(
      totalEmployees: 1248,
      presentToday: 1180,
      pendingLeaves: 24,
      monthlyPayroll: 384500,
      onLeaveToday: 44,
      lateToday: 31,
      recentLeaves: allLeaves,
      latestPayroll: payrolls().first,
    );
  }
}
