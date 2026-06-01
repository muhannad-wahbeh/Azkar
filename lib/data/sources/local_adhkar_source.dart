import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/constants/asset_paths.dart';
import '../models/category_model.dart';

class LocalAdhkarSource {
  List<CategoryModel>? _cache;

  Future<List<CategoryModel>> loadCategories({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cache != null) {
      return _cache!;
    }

    final rawJson = await rootBundle.loadString(AssetPaths.adhkarJson);
    final categories = await compute(parseAdhkarJson, rawJson);
    _cache = categories;
    return categories;
  }
}

List<CategoryModel> parseAdhkarJson(String rawJson) {
  final decoded = jsonDecode(rawJson);
  if (decoded is! List) {
    return const [];
  }

  return decoded
      .whereType<Map>()
      .map((item) => CategoryModel.fromJson(Map<String, dynamic>.from(item)))
      .toList(growable: false);
}
