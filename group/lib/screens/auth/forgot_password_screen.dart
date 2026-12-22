import 'package:flutter/material.dart';

import '../../core/assets.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../routes.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/buttons.dart';
import '../../widgets/fields.dart';
import '../../widgets/layout.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context)
        .pushReplacementNamed(AppRoutes.checkEmail, arguments: _email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 460,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CircleIconButton(
                      icon: AppIcons.chevronLeft,
                      tooltip: 'Back',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Reset your password', style: AppText.title),
                  const SizedBox(height: 6),
                  Text('Enter your email to get a reset link.',
                      style: AppText.secondary),
                  const SizedBox(height: 24),
                  AppTextField(
                    label: 'Email',
                    hint: 'alex@example.com',
                    controller: _email,
                    validator: validateEmail,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                      label: 'Send reset link',
                      onPressed: _send,
                      loading: _loading),
                  const SizedBox(height: 16),
                  Center(
                    child: TextLink('Back to log in',
                        onTap: () => Navigator.of(context).maybePop()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
