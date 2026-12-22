import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text.dart';
import '../../data/models/news_category.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/chips.dart';
import '../../widgets/layout.dart';

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key, this.editing = false});
  final bool editing;

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  late Set<NewsCategory> _selected;

  @override
  void initState() {
    super.initState();
    final current = context.read<AppState>().interests;
    _selected = current.isNotEmpty
        ? {...current}
        : {NewsCategory.general, NewsCategory.technology, NewsCategory.science};
  }

  void _toggle(NewsCategory c) => setState(() {
        if (!_selected.remove(c)) _selected.add(c);
      });

  Future<void> _save() async {
    await context.read<AppState>().setInterests(_selected);
    if (!mounted) return;
    if (widget.editing) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Interests updated')));
    } else {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = _selected.length;
    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 560,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.editing)
                const ScreenHeader(title: 'My interests')
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 36, 16, 0),
                  child: Text('Choose your interests', style: AppText.title),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, widget.editing ? 0 : 6, 16, 20),
                child: Text('Pick at least one topic', style: AppText.secondary),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final itemWidth = (c.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final (i, cat) in NewsCategory.values.indexed)
                            FadeInItem(
                              index: i,
                              child: SizedBox(
                                width: itemWidth,
                                child: PillChip(
                                  label: cat.label,
                                  icon: cat.icon,
                                  selected: _selected.contains(cat),
                                  showCheck: true,
                                  onTap: () => _toggle(cat),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              BottomActionPanel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        count == 0 ? 'Select at least one topic' : '$count selected',
                        key: ValueKey(count),
                        style: AppText.caption,
                      ),
                    ),
                    const SizedBox(height: 8),
                    PrimaryButton(
                      label: widget.editing ? 'Save' : 'Continue',
                      onPressed: count == 0 ? null : _save,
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
}
