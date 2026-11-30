/// Tolerant JSON readers: the app never crashes because the server omitted or mistyped a field.
library;

Map<String, dynamic> asMap(Object? v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) return v.map((k, value) => MapEntry(k.toString(), value));
  return const <String, dynamic>{};
}

Map<String, dynamic>? asMapOrNull(Object? v) {
  if (v is Map) return asMap(v);
  return null;
}

List<dynamic> asList(Object? v) => v is List ? v : const <dynamic>[];

List<Map<String, dynamic>> asMapList(Object? v) =>
    asList(v).whereType<Map>().map(asMap).toList(growable: false);

String asString(Object? v, [String fallback = '']) {
  if (v == null || v == false) return fallback;
  return v.toString();
}

String? asStringOrNull(Object? v) {
  if (v == null || v == false) return null;
  final s = v.toString();
  return s.isEmpty ? null : s;
}

int asInt(Object? v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.round() ?? fallback;
  return fallback;
}

int? asIntOrNull(Object? v) {
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.round();
  return null;
}

double asDouble(Object? v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v) ?? fallback;
  return fallback;
}

double? asDoubleOrNull(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v);
  return null;
}

bool asBool(Object? v, [bool fallback = false]) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final s = v.toLowerCase();
    if (s == 'true' || s == '1' || s == 'yes') return true;
    if (s == 'false' || s == '0' || s == 'no' || s.isEmpty) return false;
  }
  return fallback;
}

/// Parses an ISO 8601 string (the API sends UTC). Strings without a zone are read as UTC. Returns null when invalid.
DateTime? parseDate(Object? v) {
  if (v is! String || v.isEmpty) return null;
  var text = v.trim();
  // Odoo style "2026-10-26 09:30:00" -> ISO.
  if (RegExp(r'^\d{4}-\d{2}-\d{2} \d').hasMatch(text)) text = text.replaceFirst(' ', 'T');
  final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(text);
  final parsed = DateTime.tryParse(hasZone || !text.contains('T') ? text : '${text}Z');
  return parsed?.toUtc();
}

/// ISO 8601 UTC string for the API (second precision, `Z` suffix).
String formatApiDate(DateTime d) {
  final u = d.toUtc();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${u.year.toString().padLeft(4, '0')}-${two(u.month)}-${two(u.day)}T${two(u.hour)}:${two(u.minute)}:${two(u.second)}Z';
}
