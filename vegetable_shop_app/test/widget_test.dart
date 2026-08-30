import 'package:flutter_test/flutter_test.dart';
import 'package:vegetable_shop_app/core/theme/app_theme.dart';

void main() {
  test('the light theme builds without error', () {
    final theme = AppTheme.light;
    expect(theme.colorScheme.primary, isNotNull);
    expect(theme.scaffoldBackgroundColor, isNotNull);
  });
}
