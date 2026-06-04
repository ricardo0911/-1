enum LibraryType {
  study(value: 'study', code: 1, label: '学习', defaultTag: '去做,去做,去做!!!'),
  sport(value: 'sport', code: 2, label: '运动', defaultTag: '已识乾坤大,犹怜草木青'),
  sleep(value: 'sleep', code: 3, label: '助眠', defaultTag: '助眠'),
  unknown(value: 'unknown', code: 0, label: '未知', defaultTag: '');

  const LibraryType({
    required this.value,
    required this.code,
    required this.label,
    required this.defaultTag,
  });

  final String value;
  final int code;
  final String label;
  final String defaultTag;

  static LibraryType fromValue(String? value) {
    final normalized = value?.trim().toLowerCase() ?? '';
    for (final type in values) {
      if (type.value == normalized) {
        return type;
      }
    }
    return unknown;
  }
}
