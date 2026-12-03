T read<T>(Map<String, dynamic> json, String key) {
  final v = json[key];
  if (v is T) return v;
  throw FormatException('field "$key": expected $T, got ${v.runtimeType}');
}
