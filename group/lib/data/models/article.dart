import '../../core/assets.dart';

class Article {
  const Article({
    required this.title,
    required this.url,
    required this.sourceName,
    this.sourceId,
    this.author,
    this.description,
    this.content,
    this.imageUrl,
    this.publishedAt,
    this.category,
  });

  final String title;
  final String url;
  final String sourceName;
  final String? sourceId;
  final String? author;
  final String? description;
  final String? content;
  final String? imageUrl;
  final DateTime? publishedAt;

  final String? category;

  String get id => url;

  bool get hasImage => imageUrl != null && imageUrl!.startsWith('http');

  String get fallbackImage => AppImages.fallbackFor(url, category);

  String get categoryLabel => (category ?? 'general').toUpperCase();

  int get readMinutes {
    final c = content ?? '';
    final match = RegExp(r'\[\+(\d+) chars\]').firstMatch(c);
    final chars = (match != null ? int.parse(match.group(1)!) : 0) +
        c.length +
        (description?.length ?? 0);
    return (chars / 1100).ceil().clamp(1, 30);
  }

  String get cleanContent =>
      (content ?? '').replaceAll(RegExp(r'\s*\[\+\d+ chars\]$'), '').trim();

  bool get isRemoved =>
      title == '[Removed]' || url == 'https://removed.com' || title.isEmpty;

  Article withCategory(String? c) => Article(
        title: title,
        url: url,
        sourceName: sourceName,
        sourceId: sourceId,
        author: author,
        description: description,
        content: content,
        imageUrl: imageUrl,
        publishedAt: publishedAt,
        category: c ?? category,
      );

  factory Article.fromJson(Map<String, dynamic> json, {String? category}) {
    final source = (json['source'] as Map?)?.cast<String, dynamic>() ?? {};
    var title = (json['title'] as String? ?? '').trim();
    final sourceName = (source['name'] as String?)?.trim() ?? 'Unknown';
    final suffix = ' - $sourceName';
    if (title.endsWith(suffix)) {
      title = title.substring(0, title.length - suffix.length);
    }
    return Article(
      title: title,
      url: json['url'] as String? ?? '',
      sourceName: sourceName,
      sourceId: source['id'] as String?,
      author: (json['author'] as String?)?.trim(),
      description: (json['description'] as String?)?.trim(),
      content: json['content'] as String?,
      imageUrl: json['urlToImage'] as String?,
      publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? ''),
      category: category ?? json['category'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'source': {'id': sourceId, 'name': sourceName},
        'author': author,
        'title': title,
        'description': description,
        'url': url,
        'urlToImage': imageUrl,
        'publishedAt': publishedAt?.toIso8601String(),
        'content': content,
        'category': category,
      };

  @override
  bool operator ==(Object other) => other is Article && other.url == url;

  @override
  int get hashCode => url.hashCode;
}
