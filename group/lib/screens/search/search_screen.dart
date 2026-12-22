import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/news_category.dart';
import '../../data/services/news_api_service.dart';
import '../../state/app_state.dart';
import '../../state/feed_controller.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/feed_view.dart';
import '../../widgets/fields.dart';
import '../../widgets/layout.dart';
import '../../widgets/state_views.dart';
import '../discover/discover_screen.dart' show trendingTopics;
import 'search_filters.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery});
  final String? initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

enum _Mode { idle, typing, results }

class _SearchScreenState extends State<SearchScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  _Mode _mode = _Mode.idle;
  String _submitted = '';
  SearchFilters _filters = const SearchFilters();
  FeedController? _feed;

  static const _suggestionSeeds = [
    'summit', 'policy', 'change report', 'tech startups', 'markets',
    'elections', 'research', 'record', 'deal', 'update',
  ];

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuery;
    if (q != null && q.isNotEmpty) {
      _text.text = q;
      WidgetsBinding.instance.addPostFrameCallback((_) => _submit(q));
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    _feed?.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    setState(() => _mode = v.trim().isEmpty ? _Mode.idle : _Mode.typing);
  }

  void _submit(String raw) {
    final q = raw.trim();
    if (q.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Type something to search for.')));
      return;
    }
    if (q.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Use at least 2 characters.')));
      return;
    }
    _text.text = q;
    _text.selection = TextSelection.collapsed(offset: q.length);
    _focus.unfocus();
    context.read<AppState>().addRecentSearch(q);
    setState(() {
      _submitted = q;
      _mode = _Mode.results;
    });
    _runSearch();
  }

  void _runSearch() {
    final api = context.read<NewsApiService>();
    final q = _submitted;
    final f = _filters;
    final from = f.range.window == null
        ? null
        : DateTime.now().subtract(f.range.window!);
    Future<ArticlePage> fetch(int page, bool cacheOnly) => api
        .everything(
          query: q,
          sources: f.sources.isEmpty ? null : f.sources.join(','),
          sortBy: f.sort.apiValue,
          from: from,
          page: page,
          cacheOnly: cacheOnly,
        )
        .then((p) => ArticlePage(
              [for (final a in p.articles) a.withCategory(_guessCategory(a.title))],
              p.totalResults,
              fromCache: p.fromCache,
            ));

    if (_feed == null) {
      _feed = FeedController(fetch);
    } else {
      _feed!.updateFetcher(fetch);
    }
  }

  String _guessCategory(String title) {
    final t = title.toLowerCase();
    bool has(List<String> words) => words.any(t.contains);
    if (has(['market', 'stock', 'econom', 'bank', 'rate', 'trade', 'company'])) {
      return NewsCategory.business.name;
    }
    if (has(['ai', 'tech', 'app', 'chip', 'software', 'apple', 'google'])) {
      return NewsCategory.technology.name;
    }
    if (has(['health', 'covid', 'vaccine', 'hospital', 'disease', 'heat'])) {
      return NewsCategory.health.name;
    }
    if (has(['climate', 'wind', 'space', 'research', 'scien', 'energy'])) {
      return NewsCategory.science.name;
    }
    if (has(['game', 'cup', 'league', 'match', 'season'])) {
      return NewsCategory.sports.name;
    }
    if (has(['film', 'music', 'movie', 'show', 'star', 'gallery'])) {
      return NewsCategory.entertainment.name;
    }
    return NewsCategory.general.name;
  }

  Future<void> _openFilters() async {
    final result = await showFiltersSheet(context, _filters);
    if (result == null || !mounted) return;
    setState(() => _filters = result);
    if (_mode == _Mode.results) _runSearch();
  }

  void _setSort(SortOption s) {
    setState(() => _filters = _filters.copyWith(sort: s));
    _runSearch();
  }

  void _clearFilters() {
    setState(() => _filters = const SearchFilters());
    _runSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 1000,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Hero(
                        tag: 'search-bar',
                        child: Material(
                          type: MaterialType.transparency,
                          child: SearchBarField(
                            controller: _text,
                            focusNode: _focus,
                            autofocus: widget.initialQuery == null,
                            onChanged: _onChanged,
                            onSubmitted: _submit,
                            trailing: _mode == _Mode.results
                                ? IconButton(
                                    tooltip: 'Filters',
                                    onPressed: _openFilters,
                                    icon: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        const AppIcon(AppIcons.filter, size: 18),
                                        if (!_filters.isDefault)
                                          Positioned(
                                            right: -2,
                                            top: -2,
                                            child: Container(
                                              width: 7,
                                              height: 7,
                                              decoration: const BoxDecoration(
                                                  color: AppColors.accent,
                                                  shape: BoxShape.circle),
                                            ),
                                          ),
                                      ],
                                    ),
                                  )
                                : (_text.text.isNotEmpty
                                    ? IconButton(
                                        tooltip: 'Clear',
                                        onPressed: () {
                                          _text.clear();
                                          _onChanged('');
                                          _focus.requestFocus();
                                        },
                                        icon: const AppIcon(AppIcons.close,
                                            size: 16, color: AppColors.secondary),
                                      )
                                    : null),
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text('Cancel',
                          style: AppText.fieldLabel
                              .copyWith(color: AppColors.accent)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: switch (_mode) {
                    _Mode.idle => _IdleView(
                        key: const ValueKey('idle'), onPick: _submit),
                    _Mode.typing => _SuggestionsView(
                        key: const ValueKey('typing'),
                        query: _text.text,
                        seeds: _suggestionSeeds,
                        onPick: _submit,
                      ),
                    _Mode.results => _ResultsView(
                        key: const ValueKey('results'),
                        feed: _feed!,
                        query: _submitted,
                        filters: _filters,
                        onSort: _setSort,
                        onClearFilters: _clearFilters,
                      ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView({super.key, required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final recent = state.recentSearches;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                  child: Text('Recent searches',
                      style: AppText.headline.copyWith(fontSize: 19))),
              TextLink('Clear all', onTap: state.clearRecentSearches),
            ],
          ),
          const SizedBox(height: 6),
          for (final r in recent)
            Dismissible(
              key: ValueKey('recent-$r'),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => state.removeRecentSearch(r),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 16),
                color: AppColors.accent.withValues(alpha: 0.1),
                child: const AppIcon(AppIcons.trash, size: 18, color: AppColors.accent),
              ),
              child: InkWell(
                onTap: () => onPick(r),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.divider)),
                  ),
                  child: Row(
                    children: [
                      const AppIcon(AppIcons.clock,
                          size: 16, color: AppColors.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(r,
                              style: AppText.secondary
                                  .copyWith(color: AppColors.ink))),
                      IconButton(
                        tooltip: 'Remove',
                        visualDensity: VisualDensity.compact,
                        onPressed: () => state.removeRecentSearch(r),
                        icon: const AppIcon(AppIcons.close,
                            size: 14, color: AppColors.secondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 22),
        ],
        Text('Trending topics', style: AppText.headline.copyWith(fontSize: 19)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in trendingTopics)
              PillChip(label: '#$t', dense: true, onTap: () => onPick(t)),
          ],
        ),
      ],
    );
  }
}

class _SuggestionsView extends StatelessWidget {
  const _SuggestionsView({
    super.key,
    required this.query,
    required this.seeds,
    required this.onPick,
  });

  final String query;
  final List<String> seeds;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final recent = context.read<AppState>().recentSearches;
    final word = q.split(' ').first;
    final suggestions = <String>{
      ...recent.where((r) => r.toLowerCase().contains(q)),
      ...trendingTopics
          .map((t) => t.toLowerCase())
          .where((t) => t.startsWith(q)),
      for (final s in seeds) '$word $s',
    }.where((s) => s.toLowerCase() != q).take(6).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      children: [
        _SuggestionRow(text: query.trim(), query: q, onTap: onPick, bold: true),
        for (final s in suggestions)
          _SuggestionRow(text: s, query: q, onTap: onPick),
      ],
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    required this.text,
    required this.query,
    required this.onTap,
    this.bold = false,
  });

  final String text;
  final String query;
  final ValueChanged<String> onTap;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final lower = text.toLowerCase();
    final idx = lower.indexOf(query);
    final base = AppText.secondary.copyWith(color: AppColors.ink);
    final strong = base.copyWith(fontWeight: FontWeight.w700);
    return InkWell(
      onTap: () => onTap(text),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
        child: Row(
          children: [
            const AppIcon(AppIcons.search, size: 15, color: AppColors.secondary),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                idx < 0 || bold
                    ? TextSpan(text: text, style: bold ? strong : base)
                    : TextSpan(children: [
                        TextSpan(text: text.substring(0, idx), style: base),
                        TextSpan(
                            text: text.substring(idx, idx + query.length),
                            style: strong),
                        TextSpan(
                            text: text.substring(idx + query.length),
                            style: base),
                      ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({
    super.key,
    required this.feed,
    required this.query,
    required this.filters,
    required this.onSort,
    required this.onClearFilters,
  });

  final FeedController feed;
  final String query;
  final SearchFilters filters;
  final ValueChanged<SortOption> onSort;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return FeedView(
      controller: feed,
      headerSlivers: [
        SliverToBoxAdapter(
          child: ListenableBuilder(
            listenable: feed,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        feed.loading
                            ? 'Searching…'
                            : '${feed.items.isEmpty ? 0 : feed.total} results',
                        key: ValueKey('${feed.loading}${feed.items.length}'),
                        style: AppText.caption,
                      ),
                    ),
                  ),
                  PopupMenuButton<SortOption>(
                    initialValue: filters.sort,
                    onSelected: onSort,
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    itemBuilder: (_) => [
                      for (final s in SortOption.values)
                        PopupMenuItem(value: s, child: Text(s.label)),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Text(filters.sort.label,
                              style: AppText.fieldLabel.copyWith(fontSize: 12.5)),
                          const SizedBox(width: 4),
                          const AppIcon(AppIcons.chevronDown, size: 14),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      emptyBuilder: (context) => EmptyStateView(
        icon: AppIcons.search,
        title: "No results for '$query'",
        bullets: const [
          'Check the spelling',
          'Try more general keywords',
          'Remove some filters',
        ],
        secondaryLabel: filters.isDefault ? null : 'Clear filters',
        onSecondary: onClearFilters,
      ),
    );
  }
}
