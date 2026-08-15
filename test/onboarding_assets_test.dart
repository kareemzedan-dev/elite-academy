import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('onboarding png assets are registered and loadable', () async {
    for (final path in [
      AssetsManager.onboarding1,
      AssetsManager.onboarding2,
      AssetsManager.onboarding3,
    ]) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(1000), reason: path);
    }
  });
}
