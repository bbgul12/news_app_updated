import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/fields.dart';
import 'auth_scaffold.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agreed = false;
  bool _showAgreeError = false;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final valid = _form.currentState!.validate();
    setState(() => _showAgreeError = !_agreed);
    if (!valid || !_agreed) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    await context
        .read<AppState>()
        .signIn(email: _email.text.trim(), name: _name.text.trim());
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.interests, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Create account',
      form: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Full name',
                hint: 'Alex Morgan',
                controller: _name,
                validator: validateName,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 10),
              AppTextField(
                label: 'Email',
                hint: 'alex@example.com',
                controller: _email,
                validator: validateEmail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 10),
              AppTextField(
                label: 'Password',
                hint: 'At least 8 characters',
                controller: _password,
                obscure: true,
                validator: validatePassword,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 10),
              AppTextField(
                label: 'Confirm password',
                hint: 'Repeat password',
                controller: _confirm,
                obscure: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                validator: (v) {
                  if ((v ?? '').isEmpty) return 'Please confirm your password';
                  if (v != _password.text) return 'Passwords do not match';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              _AgreeRow(
                value: _agreed,
                error: _showAgreeError,
                onChanged: (v) => setState(() {
                  _agreed = v;
                  if (v) _showAgreeError = false;
                }),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                  label: 'Create account',
                  onPressed: _submit,
                  loading: _loading),
            ],
          ),
        ),
      ),
      footer: AuthFooter(
        text: 'Already have an account?',
        action: 'Log in',
        onTap: () =>
            Navigator.of(context).pushReplacementNamed(AppRoutes.login),
      ),
    );
  }
}

class _AgreeRow extends StatelessWidget {
  const _AgreeRow(
      {required this.value, required this.onChanged, required this.error});
  final bool value;
  final bool error;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final linkStyle = AppText.caption
        .copyWith(color: AppColors.accent, fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(6),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: Checkbox(
                  value: value,
                  onChanged: (v) => onChanged(v ?? false),
                  activeColor: AppColors.ink,
                  side: BorderSide(
                      color: error ? AppColors.error : AppColors.secondary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text.rich(TextSpan(
                  style: AppText.caption.copyWith(color: AppColors.ink),
                  children: [
                    const TextSpan(text: 'I agree to the '),
                    TextSpan(text: 'Terms', style: linkStyle),
                    const TextSpan(text: ' and '),
                    TextSpan(text: 'Privacy Policy', style: linkStyle),
                  ],
                )),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: error
              ? Padding(
                  padding: const EdgeInsets.only(left: 34, top: 2),
                  child: Text('Please accept the terms to continue',
                      style: AppText.caption.copyWith(color: AppColors.error)),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
