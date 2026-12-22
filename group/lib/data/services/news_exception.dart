enum NewsErrorKind {
  noConnection,

  timeout,

  rateLimited,

  unauthorized,

  badRequest,

  server,
}

class NewsException implements Exception {
  const NewsException(this.kind, this.message, {this.statusCode, this.hasCache = false});

  final NewsErrorKind kind;
  final String message;
  final int? statusCode;

  final bool hasCache;

  bool get isOffline =>
      kind == NewsErrorKind.noConnection || kind == NewsErrorKind.timeout;

  String get title => isOffline ? 'No internet connection' : 'Something went wrong';

  String get description => switch (kind) {
        NewsErrorKind.noConnection => 'Check your connection and try again.',
        NewsErrorKind.timeout =>
          'The server is taking too long to respond. Check your connection and try again.',
        NewsErrorKind.rateLimited =>
          'We could not load the news. The service may be busy or the request limit has been reached.',
        NewsErrorKind.unauthorized =>
          'The news service rejected our API key. Please check the configuration.',
        NewsErrorKind.badRequest => message,
        NewsErrorKind.server =>
          'We could not load the news. The service may be busy or the request limit has been reached.',
      };

  String get code => statusCode != null ? 'Error $statusCode' : kind.name;

  @override
  String toString() => 'NewsException(${kind.name}, $statusCode, $message)';
}
