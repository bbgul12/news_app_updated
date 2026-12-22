import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/assets.dart';
import '../../core/theme/app_text.dart';
import '../../widgets/buttons.dart';
import '../../widgets/layout.dart';
import '../../widgets/state_views.dart';

class CheckEmailScreen extends StatelessWidget {
  const CheckEmailScreen({super.key, required this.email});
  final String email;

  Future<void> _openMail(BuildContext context) async {
    final ok = await launchUrl(Uri(scheme: 'mailto'))
        .catchError((_) => false);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No email app found on this device.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 460,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 90),
                const IconBubble(AppIcons.mail),
                const SizedBox(height: 22),
                Text('Check your email', style: AppText.title),
                const SizedBox(height: 8),
                Text('We sent a reset link to',
                    style: AppText.secondary),
                Text(email,
                    style: AppText.fieldLabel.copyWith(fontSize: 14)),
                const SizedBox(height: 22),
                PrimaryButton(
                    label: 'Open email app',
                    onPressed: () => _openMail(context)),
                const SizedBox(height: 16),
                TextLink('Back to log in',
                    onTap: () => Navigator.of(context).maybePop()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
