// Tolerant readers for API JSON. The backend sends most numbers as strings in
// airport data and occasionally omits optional fields, so every model goes
// through these instead of hard casts.

typedef Json = Map<String, dynamic>;

String str(Object? value, [String fallback = '']) =>
    value == null ? fallback : value.toString();

String? strOrNull(Object? value) {
  if (value == null) return null;
  final s = value.toString();
  return s.isEmpty ? null : s;
}

int integer(Object? value, [int fallback = 0]) => switch (value) {
  int v => v,
  num v => v.toInt(),
  String v => int.tryParse(v) ?? double.tryParse(v)?.toInt() ?? fallback,
  _ => fallback,
};

double decimal(Object? value, [double fallback = 0]) => switch (value) {
  num v => v.toDouble(),
  String v => double.tryParse(v) ?? fallback,
  _ => fallback,
};

double? decimalOrNull(Object? value) => switch (value) {
  num v => v.toDouble(),
  String v => double.tryParse(v),
  _ => null,
};

DateTime? dateTime(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toUtc() : null;

List<T> list<T>(Object? value, T Function(Json json) parse) => value is List
    ? value
          .whereType<Map>()
          .map((e) => parse(Map<String, dynamic>.from(e)))
          .toList()
    : <T>[];

List<String> strings(Object? value) =>
    value is List ? value.map((e) => e.toString()).toList() : const [];
