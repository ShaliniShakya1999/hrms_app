/// Tolerant readers for JSON coming from Laravel, where numeric columns are
/// sometimes serialised as strings and optional relations may be absent.
class Json {
  const Json._();

  static String? optString(dynamic value) {
    if (value == null) return null;
    final text = '$value'.trim();
    if (text.isEmpty || text == 'null') return null;
    return text;
  }

  static String string(dynamic value, {String fallback = ''}) =>
      optString(value) ?? fallback;

  static int? optInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse('$value'.trim()) ?? double.tryParse('$value'.trim())?.round();
  }

  static int intValue(dynamic value, {int fallback = 0}) =>
      optInt(value) ?? fallback;

  static double? optDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse('$value'.trim());
  }

  static double doubleValue(dynamic value, {double fallback = 0}) =>
      optDouble(value) ?? fallback;

  static bool boolValue(dynamic value, {bool fallback = false}) {
    if (value is bool) return value;
    if (value == null) return fallback;
    final text = '$value'.toLowerCase().trim();
    if (['1', 'true', 'yes', 'active'].contains(text)) return true;
    if (['0', 'false', 'no', 'inactive'].contains(text)) return false;
    return fallback;
  }

  static Map<String, dynamic> map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  /// Pulls the collection out of a Laravel API response, supporting
  /// `{"data": [...]}`, `{"data": {"data": [...]}}` and bare arrays.
  static List<Map<String, dynamic>> list(dynamic payload, {String key = 'data'}) {
    dynamic current = payload;

    if (current is Map) {
      current = current.containsKey(key) ? current[key] : current.values.firstOrNull;
      if (current is Map && current.containsKey(key)) current = current[key];
    }

    if (current is! List) return const [];
    return current.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  /// Reads `meta.total` from a paginated resource collection.
  static int? total(dynamic payload) {
    if (payload is! Map) return null;
    final meta = payload['meta'];
    if (meta is Map) return optInt(meta['total']);
    return optInt(payload['total']);
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
