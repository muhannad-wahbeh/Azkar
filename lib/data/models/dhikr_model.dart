import '../../domain/entities/dhikr_entity.dart';

class DhikrModel extends DhikrEntity {
  const DhikrModel({
    required super.id,
    required super.categoryId,
    required super.categoryName,
    required super.text,
    required super.count,
    required super.audio,
    required super.filename,
  });

  factory DhikrModel.fromJson(
    Map<String, dynamic> json, {
    required int categoryId,
    required String categoryName,
  }) {
    return DhikrModel(
      id: _readInt(json['id']),
      categoryId: categoryId,
      categoryName: categoryName,
      text: (json['text'] ?? '').toString(),
      count: _readInt(json['count'], fallback: 1),
      audio: (json['audio'] ?? '').toString(),
      filename: (json['filename'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'count': count,
      'audio': audio,
      'filename': filename,
    };
  }

  static int _readInt(Object? value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
