import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../state/app_state.dart';
import '../../widgets/layout.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    BoxDecoration card() => BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(Radii.card),
        );

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 640,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ScreenHeader(title: 'Appearance'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                      decoration: card(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Text size', style: AppText.headline),
                          Slider(
                            value: s.textScale,
                            min: 0.85,
                            max: 1.3,
                            divisions: 3,
                            label: '${(s.textScale * 100).round()}%',
                            onChanged: s.setTextScale,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Small', style: AppText.caption.copyWith(fontSize: 11)),
                              Text('Large', style: AppText.caption.copyWith(fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: card(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PREVIEW',
                              style: AppText.label
                                  .copyWith(color: AppColors.secondary)),
                          const SizedBox(height: 4),
                          Text('A new chapter for city transit',
                              style: AppText.headlineSmall),
                          const SizedBox(height: 4),
                          Text(
                            'More frequent trains will make the morning commute easier for readers.',
                            style: AppText.body.copyWith(
                                fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SettingsGroup(children: [
                      ToggleTile(
                        label: 'Reduce transparency',
                        subtitle: 'Turns off blur and glass effects',
                        value: s.reduceTransparency,
                        onChanged: s.setReduceTransparency,
                      ),
                    ]),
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
