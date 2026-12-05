import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ARB key parity across app_as.arb, app_hi.arb, app_en.arb (B7)', () {
    final dir = Directory('lib/l10n');
    final en = _keys(File('${dir.path}/app_en.arb'));
    final as = _keys(File('${dir.path}/app_as.arb'));
    final hi = _keys(File('${dir.path}/app_hi.arb'));

    expect(as, equals(en), reason: 'app_as.arb keys must match app_en.arb');
    expect(hi, equals(en), reason: 'app_hi.arb keys must match app_en.arb');
  });
}

Set<String> _keys(File file) {
    final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return map.keys.where((k) => !k.startsWith('@')).toSet();
}
