import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/article.dart';
import '../data/models/news_category.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    this.bio = '',
    this.avatarColor = 0xFFE9EBEF,
  });

  final String name;
  final String email;
  final String bio;

  final int avatarColor;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  UserProfile copyWith(
          {String? name, String? email, String? bio, int? avatarColor}) =>
      UserProfile(
          name: name ?? this.name,
          email: email ?? this.email,
          bio: bio ?? this.bio,
          avatarColor: avatarColor ?? this.avatarColor);

  Map<String, dynamic> toJson() =>
      {'name': name, 'email': email, 'bio': bio, 'avatarColor': avatarColor};

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
      name: j['name'] as String? ?? '',
      email: j['email'] as String? ?? '',
      bio: j['bio'] as String? ?? '',
      avatarColor: j['avatarColor'] as int? ?? 0xFFE9EBEF);
}

class HistoryEntry {
  const HistoryEntry(this.article, this.readAt);
  final Article article;
  final DateTime readAt;

  Map<String, dynamic> toJson() =>
      {'article': article.toJson(), 'readAt': readAt.toIso8601String()};

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        Article.fromJson((j['article'] as Map).cast<String, dynamic>()),
        DateTime.tryParse(j['readAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class NotificationPrefs {
  const NotificationPrefs({
    this.breaking = true,
    this.dailyDigest = true,
    this.deliveryMinutes = 8 * 60,
    this.followedSources = false,
    this.categories = const {NewsCategory.technology},
  });

  final bool breaking;
  final bool dailyDigest;
  final int deliveryMinutes;
  final bool followedSources;
  final Set<NewsCategory> categories;

  NotificationPrefs copyWith({
    bool? breaking,
    bool? dailyDigest,
    int? deliveryMinutes,
    bool? followedSources,
    Set<NewsCategory>? categories,
  }) =>
      NotificationPrefs(
        breaking: breaking ?? this.breaking,
        dailyDigest: dailyDigest ?? this.dailyDigest,
        deliveryMinutes: deliveryMinutes ?? this.deliveryMinutes,
        followedSources: followedSources ?? this.followedSources,
        categories: categories ?? this.categories,
      );

  Map<String, dynamic> toJson() => {
        'breaking': breaking,
        'dailyDigest': dailyDigest,
        'deliveryMinutes': deliveryMinutes,
        'followedSources': followedSources,
        'categories': categories.map((c) => c.name).toList(),
      };

  factory NotificationPrefs.fromJson(Map<String, dynamic> j) =>
      NotificationPrefs(
        breaking: j['breaking'] as bool? ?? true,
        dailyDigest: j['dailyDigest'] as bool? ?? true,
        deliveryMinutes: j['deliveryMinutes'] as int? ?? 480,
        followedSources: j['followedSources'] as bool? ?? false,
        categories: ((j['categories'] as List?) ?? const [])
            .map((e) => NewsCategory.tryParse(e as String?))
            .whereType<NewsCategory>()
            .toSet(),
      );
}

class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    _load();
  }

  final SharedPreferences _prefs;

  bool onboardingDone = false;
  UserProfile? user;
  Set<NewsCategory> interests = {};
  final List<Article> _bookmarks = [];
  final List<HistoryEntry> _history = [];
  Set<String> followedSources = {};
  List<String> recentSearches = [];
  NewsCountry country = NewsCountry.us;
  double textScale = 1.0;
  bool reduceTransparency = false;
  NotificationPrefs notifications = const NotificationPrefs();

  List<Article> get bookmarks => List.unmodifiable(_bookmarks);
  List<HistoryEntry> get history => List.unmodifiable(_history);
  bool get isLoggedIn => user != null;
  bool get hasInterests => interests.isNotEmpty;

  void _load() {
    onboardingDone = _prefs.getBool('onboardingDone') ?? false;
    final u = _prefs.getString('user');
    if (u != null) user = UserProfile.fromJson(jsonDecode(u));
    interests = (_prefs.getStringList('interests') ?? [])
        .map(NewsCategory.tryParse)
        .whereType<NewsCategory>()
        .toSet();
    _bookmarks
      ..clear()
      ..addAll(_decodeList('bookmarks').map(Article.fromJson));
    _history
      ..clear()
      ..addAll(_decodeList('history').map(HistoryEntry.fromJson));
    followedSources = (_prefs.getStringList('followed') ??
            const ['bbc-news', 'techcrunch', 'the-verge'])
        .toSet();
    recentSearches = _prefs.getStringList('recentSearches') ??
        ['climate summit', 'electric cars', 'space launch', 'interest rates'];
    country = NewsCountry.fromCode(_prefs.getString('country'));
    textScale = _prefs.getDouble('textScale') ?? 1.0;
    reduceTransparency = _prefs.getBool('reduceTransparency') ?? false;
    final n = _prefs.getString('notifications');
    if (n != null) notifications = NotificationPrefs.fromJson(jsonDecode(n));
  }

  List<Map<String, dynamic>> _decodeList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<Map>().map((e) => e.cast<String, dynamic>()).toList();
    } catch (_) {
      return [];
    }
  }

  void _saveBookmarks() => _prefs.setString(
      'bookmarks', jsonEncode(_bookmarks.map((a) => a.toJson()).toList()));

  void _saveHistory() => _prefs.setString(
      'history', jsonEncode(_history.map((h) => h.toJson()).toList()));

  Future<void> completeOnboarding() async {
    onboardingDone = true;
    await _prefs.setBool('onboardingDone', true);
    notifyListeners();
  }

  Future<void> signIn({required String email, String? name}) async {
    final existing = user;
    user = (existing != null && existing.email == email)
        ? existing
        : UserProfile(
            name: name ?? _nameFromEmail(email),
            email: email,
            bio: 'Interested in climate, cities, and the technology shaping everyday life.',
          );
    await _prefs.setString('user', jsonEncode(user!.toJson()));
    notifyListeners();
  }

  String _nameFromEmail(String email) {
    final local = email.split('@').first.replaceAll(RegExp(r'[._\-]+'), ' ');
    return local
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  Future<void> updateProfile(UserProfile profile) async {
    user = profile;
    await _prefs.setString('user', jsonEncode(profile.toJson()));
    notifyListeners();
  }

  Future<void> logOut() async {
    user = null;
    await _prefs.remove('user');
    notifyListeners();
  }

  Future<void> setInterests(Set<NewsCategory> value) async {
    interests = {...value};
    await _prefs.setStringList(
        'interests', interests.map((c) => c.name).toList());
    notifyListeners();
  }

  List<NewsCategory> get orderedCategories {
    final ordered = NewsCategory.values.where(interests.contains).toList();
    return [
      ...ordered,
      ...NewsCategory.values.where((c) => !interests.contains(c)),
    ];
  }

  bool isBookmarked(Article a) => _bookmarks.any((b) => b.url == a.url);

  bool toggleBookmark(Article a) {
    final idx = _bookmarks.indexWhere((b) => b.url == a.url);
    final added = idx < 0;
    if (added) {
      _bookmarks.insert(0, a);
    } else {
      _bookmarks.removeAt(idx);
    }
    _saveBookmarks();
    notifyListeners();
    return added;
  }

  void removeBookmark(Article a) {
    _bookmarks.removeWhere((b) => b.url == a.url);
    _saveBookmarks();
    notifyListeners();
  }

  void restoreBookmark(Article a, int index) {
    _bookmarks.insert(index.clamp(0, _bookmarks.length), a);
    _saveBookmarks();
    notifyListeners();
  }

  void markRead(Article a) {
    _history.removeWhere((h) => h.article.url == a.url);
    _history.insert(0, HistoryEntry(a, DateTime.now()));
    if (_history.length > 100) _history.removeLast();
    _saveHistory();
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    _saveHistory();
    notifyListeners();
  }

  bool isFollowing(String sourceId) => followedSources.contains(sourceId);

  void toggleFollow(String sourceId) {
    if (!followedSources.remove(sourceId)) followedSources.add(sourceId);
    _prefs.setStringList('followed', followedSources.toList());
    notifyListeners();
  }

  void addRecentSearch(String q) {
    final query = q.trim();
    if (query.isEmpty) return;
    recentSearches
      ..removeWhere((s) => s.toLowerCase() == query.toLowerCase())
      ..insert(0, query);
    if (recentSearches.length > 8) recentSearches = recentSearches.sublist(0, 8);
    _prefs.setStringList('recentSearches', recentSearches);
    notifyListeners();
  }

  void removeRecentSearch(String q) {
    recentSearches.remove(q);
    _prefs.setStringList('recentSearches', recentSearches);
    notifyListeners();
  }

  void clearRecentSearches() {
    recentSearches = [];
    _prefs.setStringList('recentSearches', recentSearches);
    notifyListeners();
  }

  void setCountry(NewsCountry c) {
    country = c;
    _prefs.setString('country', c.code);
    notifyListeners();
  }

  void setTextScale(double v) {
    textScale = v;
    _prefs.setDouble('textScale', v);
    notifyListeners();
  }

  void setReduceTransparency(bool v) {
    reduceTransparency = v;
    _prefs.setBool('reduceTransparency', v);
    notifyListeners();
  }

  void setNotifications(NotificationPrefs n) {
    notifications = n;
    _prefs.setString('notifications', jsonEncode(n.toJson()));
    notifyListeners();
  }
}
