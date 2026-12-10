/// Small, strict readers for decoding API JSON.
///
/// A missing or mistyped field throws a [FormatException] naming the field,
/// which `guardApiCall` turns into an `InvalidResponseException`.
extension type const Json(Map<String, dynamic> _map) {
  String string(String key) => _read<String>(key);

  String? optionalString(String key) => _read<String?>(key);

  bool boolean(String key) => _read<bool>(key);

  List<String> strings(String key) {
    final value = _read<List<dynamic>>(key);
    return [
      for (final (index, item) in value.indexed)
        if (item is String)
          item
        else
          throw FormatException('"$key[$index]" should be a string, got $item'),
    ];
  }

  Json object(String key) => Json(_read<Map<String, dynamic>>(key));

  Json? optionalObject(String key) {
    final value = _read<Map<String, dynamic>?>(key);
    return value == null ? null : Json(value);
  }

  List<Json> objects(String key) => [
    for (final (index, item) in _read<List<dynamic>>(key).indexed)
      if (item is Map<String, dynamic>)
        Json(item)
      else
        throw FormatException('"$key[$index]" should be an object, got $item'),
  ];

  T _read<T>(String key) {
    final value = _map[key];
    if (value is T) return value;
    throw FormatException(
      _map.containsKey(key)
          ? '"$key" should be $T, got ${value.runtimeType}'
          : 'Missing "$key"',
    );
  }
}
