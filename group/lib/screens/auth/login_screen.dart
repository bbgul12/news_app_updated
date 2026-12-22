import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../widgets/buttons.dart';
import '../../widgets/fields.dart';
import 'auth_scaffold.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final state = context.read<AppState>();
    await state.signIn(email: _email.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushNamedAndRemoveUntil(
        state.hasInterests ? AppRoutes.home : AppRoutes.interests,
        (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Welcome back',
      form: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Email',
                hint: 'alex@example.com',
                controller: _email,
                validator: validateEmail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Password',
                hint: '••••••••',
                controller: _password,
                obscure: true,
                validator: validatePassword,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                autofillHints: const [AutofillHints.password],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: TextLink('Forgot password?',
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.forgot)),
                ),
              ),
              PrimaryButton(
                  label: 'Log in', onPressed: _submit, loading: _loading),
            ],
          ),
        ),
      ),
      footer: AuthFooter(
        text: "Don't have an account?",
        action: 'Sign up',
        onTap: () =>
            Navigator.of(context).pushReplacementNamed(AppRoutes.signup),
      ),
    );
  }
}
