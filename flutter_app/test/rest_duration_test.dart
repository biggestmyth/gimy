import 'package:flutter_test/flutter_test.dart';
import 'package:gimy/features/settings/rest_duration.dart';

void main() {
  test('custom rest duration is valid only from 5 seconds to 10 minutes', () {
    expect(isValidRestDuration(4), false);
    expect(isValidRestDuration(5), true);
    expect(isValidRestDuration(600), true);
    expect(isValidRestDuration(601), false);
  });

  test('custom rest is saveable only when valid and changed', () {
    expect(shouldSaveCustomRest(saved: 90, draft: 90), false);
    expect(shouldSaveCustomRest(saved: 90, draft: 4), false);
    expect(shouldSaveCustomRest(saved: 90, draft: 95), true);
  });
}
