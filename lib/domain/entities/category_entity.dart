import 'dhikr_entity.dart';

class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.category,
    required this.audio,
    required this.filename,
    required this.adhkar,
  });

  final int id;
  final String category;
  final String audio;
  final String filename;
  final List<DhikrEntity> adhkar;

  int get dhikrCount => adhkar.length;
}
