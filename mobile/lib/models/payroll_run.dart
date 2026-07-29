import '../core/json_utils.dart';

/// Mirrors `App\Http\Resources\v1\PayrollResource`.
class PayrollRun {
  const PayrollRun({
    required this.id,
    required this.title,
    this.month,
    this.year,
    this.status = 'draft',
    this.totalNetPay = 0,
    this.payslipsCount = 0,
    this.createdAt,
  });

  final int id;
  final String title;
  final int? month;
  final int? year;
  final String status;
  final num totalNetPay;
  final int payslipsCount;
  final String? createdAt;

  factory PayrollRun.fromJson(Map<String, dynamic> json) {
    final month = Json.optInt(json['month']);
    final year = Json.optInt(json['year']);
    return PayrollRun(
      id: Json.intValue(json['id']),
      title: Json.string(json['title'], fallback: 'Payroll $month/$year'),
      month: month,
      year: year,
      status: Json.string(json['status'], fallback: 'draft').toLowerCase(),
      totalNetPay: Json.doubleValue(json['total_net_pay']),
      payslipsCount: Json.intValue(json['payslips_count']),
      createdAt: Json.optString(json['created_at']),
    );
  }

  bool get isCompleted => status == 'completed' || status == 'paid';
  bool get isProcessing => status == 'processing';
}

/// Employee-facing payslip card.
///
/// The v1 API has no payslip endpoint yet, so these are derived locally from
/// payroll runs and clearly labelled as such in the UI.
class PayslipSummary {
  const PayslipSummary({
    required this.title,
    required this.period,
    required this.netPay,
    this.gross,
    this.deductions,
    this.status = 'paid',
  });

  final String title;
  final String period;
  final num netPay;
  final num? gross;
  final num? deductions;
  final String status;
}
