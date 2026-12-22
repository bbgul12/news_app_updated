class NewsSource {
  const NewsSource({
    required this.id,
    required this.name,
    this.description = '',
    this.url,
    this.category = 'general',
    this.country,
  });

  final String id;
  final String name;
  final String description;
  final String? url;
  final String category;
  final String? country;

  String get initials {
    final words = name
        .replaceAll(RegExp(r'[^A-Za-z0-9 ]'), ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final w = words.first;
      return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  factory NewsSource.fromJson(Map<String, dynamic> json) => NewsSource(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: (json['description'] as String? ?? '').trim(),
        url: json['url'] as String?,
        category: json['category'] as String? ?? 'general',
        country: json['country'] as String?,
      );
}
