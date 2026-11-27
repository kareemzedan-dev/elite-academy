/// Compile-time screenshot-review switch.
///
/// Default is protection on. Review APKs:
/// `flutter build apk --release --dart-define=ALLOW_SCREENSHOTS=true`
/// with env `ALLOW_SCREENSHOTS=true` so Android skips FLAG_SECURE too.
const bool kAllowScreenshots = bool.fromEnvironment('ALLOW_SCREENSHOTS');
