class AudioPathResolver {
  const AudioPathResolver._();

  static String resolve(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    final withoutLeadingSlash = trimmed.replaceFirst(RegExp(r'^/+'), '');
    if (withoutLeadingSlash.startsWith('assets/')) {
      return withoutLeadingSlash;
    }
    if (withoutLeadingSlash.startsWith('audio/')) {
      return 'assets/$withoutLeadingSlash';
    }
    return 'assets/audio/$withoutLeadingSlash';
  }
}
