class DhikrEntity {
  const DhikrEntity({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.text,
    required this.count,
    required this.audio,
    required this.filename,
  });

  final int id;
  final int categoryId;
  final String categoryName;
  final String text;
  final int count;
  final String audio;
  final String filename;

  String get storageKey => '${categoryId}_$id';
}
