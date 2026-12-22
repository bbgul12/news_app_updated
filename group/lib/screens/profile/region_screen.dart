import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../data/models/news_category.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/layout.dart';

class RegionScreen extends StatelessWidget {
  const RegionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'Region'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    SettingsGroup(children: [
                      SettingsTile(
                        label: 'Language',
                        value: 'English',
                        trailing: const AppIcon(AppIcons.lock,
                            size: 16, color: AppColors.secondary),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    const SectionHeader('Country for top headlines'),
                    RadioGroup<NewsCountry>(
                      groupValue: s.country,
                      onChanged: (c) {
                        if (c != null) s.setCountry(c);
                      },
                      child: SettingsGroup(children: [
                        for (final c in NewsCountry.values)
                          SettingsTile(
                            label: c.label,
                            onTap: () => s.setCountry(c),
                            trailing: SizedBox(
                              height: 22,
                              child: Radio<NewsCountry>(
                                value: c,
                                activeColor: AppColors.ink,
                              ),
                            ),
                          ),
                      ]),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Some regions have fewer stories available on the free news plan.',
                      style: AppText.caption,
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
