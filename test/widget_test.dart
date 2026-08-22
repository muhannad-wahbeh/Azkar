import 'package:azkar/data/sources/local_adhkar_source.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled adhkar json parses into categories and adhkar', () async {
    final rawJson = await rootBundle.loadString('assets/data/adhkar.json');
    final categories = parseAdhkarJson(rawJson);

    expect(categories.length, 132);
    expect(categories.first.category, isNotEmpty);
    expect(categories.first.adhkar, isNotEmpty);
  });
}
