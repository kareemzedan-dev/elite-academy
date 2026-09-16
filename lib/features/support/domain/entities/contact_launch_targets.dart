class ContactLaunchTargets {
  ContactLaunchTargets._();

  static String? _trimmed(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty || value.toLowerCase() == 'null') return null;
    return value;
  }

  static String? digits(String? raw) {
    final value = _trimmed(raw);
    if (value == null) return null;
    final digits = value.replaceAll(RegExp(r'[^\d]'), '');
    return digits.isEmpty ? null : digits;
  }

  static Uri? tel(String? raw) {
    final phone = digits(raw);
    if (phone == null) return null;
    return Uri.parse('tel:+$phone');
  }

  static Uri? whatsapp(String? raw) {
    final phone = digits(raw);
    if (phone == null) return null;
    return Uri.parse('https://wa.me/$phone');
  }

  static Uri? email(String? raw) {
    final value = _trimmed(raw);
    if (value == null || !value.contains('@')) return null;
    return Uri.parse('mailto:$value');
  }

  static Uri? web(String? raw) {
    final value = _trimmed(raw);
    if (value == null) return null;
    final uri = Uri.tryParse(value);
    if (uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty) {
      return uri;
    }
    final handle = value.replaceFirst(RegExp(r'^@'), '');
    if (handle.isEmpty) return null;
    return Uri.parse('https://instagram.com/$handle');
  }
}
