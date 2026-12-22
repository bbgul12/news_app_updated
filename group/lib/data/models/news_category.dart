import '../../core/assets.dart';

enum NewsCategory {
  general('General', AppIcons.general),
  business('Business', AppIcons.business),
  technology('Technology', AppIcons.technology),
  sports('Sports', AppIcons.sports),
  health('Health', AppIcons.health),
  science('Science', AppIcons.science),
  entertainment('Entertainment', AppIcons.entertainment);

  const NewsCategory(this.label, this.icon);

  final String label;
  final String icon;

  String get cover => AppImages.categoryCovers[name]!;

  static NewsCategory? tryParse(String? value) {
    for (final c in values) {
      if (c.name == value) return c;
    }
    return null;
  }
}

enum NewsCountry {
  us('United States'),
  gb('United Kingdom'),
  ca('Canada'),
  au('Australia'),
  inCountry('India', isoCode: 'in'),
  de('Germany');

  const NewsCountry(this.label, {this.isoCode});

  final String label;
  final String? isoCode;

  String get code => isoCode ?? name;

  static NewsCountry fromCode(String? code) =>
      values.firstWhere((c) => c.code == code, orElse: () => NewsCountry.us);
}

enum SortOption {
  newest('Newest', 'publishedAt'),
  relevance('Relevance', 'relevancy'),
  popularity('Popularity', 'popularity');

  const SortOption(this.label, this.apiValue);
  final String label;
  final String apiValue;
}

enum DateRange {
  any('Any time', null),
  today('Today', Duration(days: 1)),
  week('This week', Duration(days: 7)),
  month('This month', Duration(days: 30));

  const DateRange(this.label, this.window);
  final String label;
  final Duration? window;
}
