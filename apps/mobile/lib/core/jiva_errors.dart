// How a JIVA refusal reads: a 422 lists `{field, message, code}` entries;
// other refusals are a plain `{"detail": "…"}`.

/// The first refusal's code and message. The code is `rejected` when JIVA
/// gives none.
(String code, String message) jivaRefusal(Object? data) {
  final detail = data is Map ? data['detail'] : null;
  if (detail is String) return ('rejected', detail);
  if (detail is List && detail.isNotEmpty && detail.first is Map) {
    final first = detail.first as Map;
    final code = first['code'];
    final message = first['message'];
    return (
      code is String && code.isNotEmpty ? code : 'rejected',
      message is String ? message : '',
    );
  }
  return ('rejected', '');
}
