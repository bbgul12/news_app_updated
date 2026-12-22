import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/news_category.dart';
import '../../state/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/glass.dart';

class SearchFilters {
  const SearchFilters({
    this.range = DateRange.any,
    this.sources = const {},
    this.sort = SortOption.newest,
  });

  final DateRange range;
  final Set<String> sources;
  final SortOption sort;

  bool get isDefault =>
      range == DateRange.any && sources.isEmpty && sort == SortOption.newest;

  SearchFilters copyWith(
          {DateRange? range, Set<String>? sources, SortOption? sort}) =>
      SearchFilters(
        range: range ?? this.range,
        sources: sources ?? this.sources,
        sort: sort ?? this.sort,
      );
}

const filterSources = <String, String>{
  'bbc-news': 'BBC News',
  'reuters': 'Reuters',
  'associated-press': 'AP',
  'the-verge': 'The Verge',
  'techcrunch': 'TechCrunch',
  'cnn': 'CNN',
  'bloomberg': 'Bloomberg',
  'wired': 'Wired',
  'al-jazeera-english': 'Al Jazeera',
};

Future<SearchFilters?> showFiltersSheet(
    BuildContext context, SearchFilters current) {
  final reduce = context.read<AppState>().reduceTransparency;
  return showGeneralDialog<SearchFilters>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: 'Close filters',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, _, _) => Material(
      type: MaterialType.transparency,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: SizedBox(
            width: double.infinity,
            child: _FiltersSheet(initial: current),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
      final slide = animation.drive(
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
      );
      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: animation,
                builder: (_, _) => _backdrop(animation.value, reduce),
              ),
            ),
          ),
          SlideTransition(position: slide, child: child),
        ],
      );
    },
  );
}

Widget _backdrop(double t, bool reduce) {
  if (reduce) {
    return ColoredBox(
        color: Color.lerp(const Color(0x000E1116), const Color(0x590E1116), t)!);
  }
  final sigma = GlassStyle.blur.sigma / 2 * t;
  return BackdropFilter(
    filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
    child: ColoredBox(
        color: Color.lerp(const Color(0x00FFFFFF), GlassStyle.blur.tint, t)!),
  );
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({required this.initial});
  final SearchFilters initial;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late SearchFilters _f = widget.initial;
  bool _allSources = false;
  double _drag = 0;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: _dragging ? Duration.zero : const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _drag, 0),
        child: _sheet(context),
      );

  Widget _sheet(BuildContext context) {
    final sourceEntries = filterSources.entries.toList();
    final visible = _allSources ? sourceEntries : sourceEntries.take(4).toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85, maxWidth: 640),
      child: Glass(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (_) => setState(() => _dragging = true),
                onVerticalDragUpdate: (d) => setState(() {
                  final next = _drag + d.delta.dy;
                  _drag = next < 0 ? 0.0 : next;
                }),
                onVerticalDragEnd: (d) {
                  if (_drag > 120 || (d.primaryVelocity ?? 0) > 700) {
                    Navigator.of(context).pop();
                  } else {
                    setState(() {
                      _dragging = false;
                      _drag = 0;
                    });
                  }
                },
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.muted,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Filters', style: AppText.title),
                      const SizedBox(height: 16),
                      _label('Date'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final r in DateRange.values)
                            PillChip(
                              label: r.label,
                              dense: true,
                              selected: _f.range == r,
                              onTap: () =>
                                  setState(() => _f = _f.copyWith(range: r)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _label('Sources'),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        alignment: Alignment.topLeft,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final e in visible)
                              PillChip(
                                label: e.value,
                                dense: true,
                                selected: _f.sources.contains(e.key),
                                onTap: () => setState(() {
                                  final s = {..._f.sources};
                                  if (!s.remove(e.key)) s.add(e.key);
                                  _f = _f.copyWith(sources: s);
                                }),
                              ),
                            if (!_allSources)
                              PillChip(
                                label: '+ More',
                                dense: true,
                                onTap: () => setState(() => _allSources = true),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _label('Sort by'),
                      RadioGroup<SortOption>(
                        groupValue: _f.sort,
                        onChanged: (v) =>
                            setState(() => _f = _f.copyWith(sort: v)),
                        child: Column(
                          children: [
                            for (final s in SortOption.values)
                              InkWell(
                                onTap: () => setState(
                                    () => _f = _f.copyWith(sort: s)),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: Text(s.label,
                                              style: AppText.secondary
                                                  .copyWith(
                                                      color: AppColors.ink))),
                                      Radio<SortOption>(
                                        value: s,
                                        activeColor: AppColors.ink,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Row(
                  children: [
                    TextLink('Reset',
                        size: 14,
                        onTap: () => setState(() => _f = const SearchFilters())),
                    const SizedBox(width: 16),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Apply filters',
                        onPressed: () => Navigator.of(context).pop(_f),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: AppText.fieldLabel),
      );
}
