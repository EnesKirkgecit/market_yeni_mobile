import 'package:flutter_test/flutter_test.dart';
import 'package:market_yeni_mobile/core/app_core.dart';

void main() {
  test('parse helpers work as expected', () {
    expect(parseDouble('12,5'), 12.5);
    expect(parseInt('42'), 42);
    expect(readString(null, fallback: 'x'), 'x');
  });
}
