import 'package:flutter_test/flutter_test.dart';
import 'package:wayfa/core/localization/app_strings.dart';

void main() {
  test('every string key has English, Russian and Kazakh text', () {
    for (final e in kStrings.entries) {
      expect(e.value.length, 3, reason: e.key);
      for (final v in e.value) {
        expect(v.trim().isNotEmpty, true, reason: e.key);
      }
    }
  });
}
