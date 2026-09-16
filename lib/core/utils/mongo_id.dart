/// Unwraps Mongo ids that may arrive as a string, `{ "\$oid": "..." }`, or nested maps.
String extractMongoId(dynamic value) {
  if (value == null) return '';
  if (value is String) return value.trim();
  if (value is Map) {
    return extractMongoId(
      value[r'$oid'] ?? value['_id'] ?? value['id'] ?? value['oid'],
    );
  }
  return value.toString().trim();
}
