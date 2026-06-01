import '../../domain/entities/category_entity.dart';
import 'dhikr_model.dart';

class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.category,
    required super.audio,
    required super.filename,
    required List<DhikrModel> super.adhkar,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final id = _readInt(json['id']);
    final category = (json['category'] ?? '').toString();
    final rawItems = json['array'];
    final items = rawItems is List ? rawItems : const [];

    return CategoryModel(
      id: id,
      category: category,
      audio: (json['audio'] ?? '').toString(),
      filename: (json['filename'] ?? '').toString(),
      adhkar: items
          .whereType<Map>()
          .map(
            (item) => DhikrModel.fromJson(
              Map<String, dynamic>.from(item),
              categoryId: id,
              categoryName: category,
            ),
          )
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'audio': audio,
      'filename': filename,
      'array': adhkar
          .whereType<DhikrModel>()
          .map((dhikr) => dhikr.toJson())
          .toList(growable: false),
    };
  }

  static int _readInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
