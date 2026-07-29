import 'app_config.dart';

/// Display helpers. Hand-rolled instead of pulling in `intl` so the app stays
/// dependency-light and formats identically to the web dashboard.
class Fmt {
  const Fmt._();

  static const List<String> _monthsShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _monthsLong = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const List<String> _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  /// Accepts `2026-07-29`, `2026-07-29 09:02:00` and full ISO-8601 strings.
  static DateTime? parseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim().replaceFirst(' ', 'T'))?.toLocal();
  }

  /// Accepts `09:02:00`, `09:02` or a full timestamp and returns `09:02 AM`.
  static String? time(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final value = raw.trim();

    int? hour;
    int? minute;

    final parsed = parseDate(value);
    if (parsed != null && value.contains('-')) {
      hour = parsed.hour;
      minute = parsed.minute;
    } else {
      final parts = value.split(':');
      if (parts.length >= 2) {
        hour = int.tryParse(parts[0]);
        minute = int.tryParse(parts[1]);
      }
    }

    if (hour == null || minute == null) return value;
    return _clockLabel(hour, minute);
  }

  static String clock(DateTime value) => _clockLabel(value.hour, value.minute);

  static String _clockLabel(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final normalised = hour % 12 == 0 ? 12 : hour % 12;
    return '${_pad(normalised)}:${_pad(minute)} $period';
  }

  /// `Jul 29, 2026`
  static String date(String? raw) {
    final value = parseDate(raw);
    if (value == null) return raw?.trim().isNotEmpty == true ? raw!.trim() : '—';
    return '${_monthsShort[value.month - 1]} ${value.day}, ${value.year}';
  }

  /// `2026-07-29`
  static String isoDate(DateTime value) =>
      '${value.year}-${_pad(value.month)}-${_pad(value.day)}';

  /// `2026-07-29 09:02:00`
  static String isoDateTime(DateTime value) =>
      '${isoDate(value)} ${_pad(value.hour)}:${_pad(value.minute)}:${_pad(value.second)}';

  /// `Jul 29 – Aug 02, 2026`
  static String dateRange(String? from, String? to) {
    final start = parseDate(from);
    final end = parseDate(to);
    if (start == null || end == null) return '${date(from)} – ${date(to)}';
    if (start.year == end.year && start.month == end.month && start.day == end.day) {
      return date(from);
    }
    if (start.year == end.year) {
      return '${_monthsShort[start.month - 1]} ${start.day} – '
          '${_monthsShort[end.month - 1]} ${end.day}, ${end.year}';
    }
    return '${date(from)} – ${date(to)}';
  }

  /// `July 2026`
  static String monthYear(int? month, int? year) {
    if (month == null || year == null) return '—';
    if (month < 1 || month > 12) return '$year';
    return '${_monthsLong[month - 1]} $year';
  }

  /// `Wednesday, Jul 29`
  static String weekdayHeadline(DateTime value) =>
      '${_weekdays[value.weekday - 1]}, ${_monthsShort[value.month - 1]} ${value.day}';

  /// `1,248`
  static String number(num? value) {
    if (value == null) return '0';
    final isNegative = value < 0;
    final digits = value.abs().round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return '${isNegative ? '-' : ''}$buffer';
  }

  /// `$384,500.00`
  static String currency(num? value, {int decimals = 2}) {
    final amount = value ?? 0;
    final whole = number(amount.abs().truncate());
    final sign = amount < 0 ? '-' : '';
    if (decimals == 0) return '$sign${AppConfig.currencySymbol}$whole';
    final fraction = ((amount.abs() - amount.abs().truncate()) * 100)
        .round()
        .clamp(0, 99)
        .toString()
        .padLeft(2, '0');
    return '$sign${AppConfig.currencySymbol}$whole.$fraction';
  }

  /// `$384.5K`
  static String currencyCompact(num? value) {
    final amount = (value ?? 0).toDouble();
    final absolute = amount.abs();
    if (absolute >= 10000000) {
      return '${AppConfig.currencySymbol}${(amount / 1000000).toStringAsFixed(1)}M';
    }
    if (absolute >= 100000) {
      return '${AppConfig.currencySymbol}${(amount / 1000).toStringAsFixed(1)}K';
    }
    return currency(amount, decimals: 0);
  }

  /// `AD` for `Admin User` — same rule as the web `getInitials()` helper.
  static String initials(String? name) {
    final value = (name ?? '').trim();
    if (value.isEmpty) return 'EE';
    final parts = value.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.map((p) => p[0]).join().toUpperCase();
    return letters.length <= 2 ? letters : letters.substring(0, 2);
  }

  /// `2h 45m` from a minute count.
  static String duration(int minutes) {
    if (minutes <= 0) return '0m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  /// `Pending` from `pending`.
  static String titleCase(String? raw) {
    final value = (raw ?? '').trim().replaceAll('_', ' ');
    if (value.isEmpty) return '—';
    return value
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  static String _pad(int value) => value.toString().padLeft(2, '0');
}
