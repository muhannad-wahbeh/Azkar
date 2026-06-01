import 'dart:io';

import 'package:azkar/data/sources/local_adhkar_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bundled adhkar json parses into categories and adhkar', () {
    final rawJson = File('assets/data/adhkar.json').readAsStringSync();
    final categories = parseAdhkarJson(rawJson);

    expect(categories.length, 132);
    expect(categories.first.category, isNotEmpty);
    expect(categories.first.adhkar, isNotEmpty);
  });
}
