import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/assets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../state/app_state.dart';
import '../../widgets/app_icon.dart';
import '../../widgets/buttons.dart';
import '../../widgets/fields.dart';
import '../../widgets/layout.dart';
import 'settings_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const _palette = [
    0xFFE9EBEF, 0xFFFDE2E4, 0xFFE2ECFD, 0xFFE3F5E9, 0xFFFFF1D6, 0xFFEDE4FB,
  ];

  final _form = GlobalKey<FormState>();
  late final UserProfile _initial = context.read<AppState>().user ??
      const UserProfile(name: '', email: '');
  late final _name = TextEditingController(text: _initial.name);
  late final _email = TextEditingController(text: _initial.email);
  late final _bio = TextEditingController(text: _initial.bio);
  late int _color = _initial.avatarColor;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _bio.dispose();
    super.dispose();
  }

  String get _initials =>
      UserProfile(name: _name.text, email: '').initials;

  Future<void> _pickColor() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF7F8FA),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Avatar color', style: AppText.headline),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final c in _palette)
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx, c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: c == _color
                                  ? AppColors.ink
                                  : Colors.transparent,
                              width: 2),
                        ),
                        child: Monogram(_initials, size: 48, color: Color(c)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _color = picked);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    await context.read<AppState>().updateProfile(_initial.copyWith(
          name: _name.text.trim(),
          email: _email.text.trim(),
          bio: _bio.text.trim(),
          avatarColor: _color,
        ));
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 560,
          child: Column(
            children: [
              const ScreenHeader(title: 'Edit profile'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: GestureDetector(
                            onTap: _pickColor,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Hero(
                                  tag: 'avatar',
                                  child: ListenableBuilder(
                                    listenable: _name,
                                    builder: (_, _) => Monogram(_initials,
                                        size: 72, color: Color(_color)),
                                  ),
                                ),
                                Positioned(
                                  right: -4,
                                  bottom: -2,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: AppColors.ink,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 2),
                                    ),
                                    child: const Center(
                                        child: AppIcon(AppIcons.camera,
                                            size: 13, color: Colors.white)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Center(
                            child: TextLink('Change photo', onTap: _pickColor)),
                        const SizedBox(height: 14),
                        AppTextField(
                          label: 'Full name',
                          controller: _name,
                          validator: validateName,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Email',
                          controller: _email,
                          validator: validateEmail,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 12),
                        AppTextField(
                          label: 'Short bio',
                          controller: _bio,
                          maxLines: 3,
                          validator: (v) => (v ?? '').length > 160
                              ? 'Keep it under 160 characters'
                              : null,
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                            label: 'Save changes',
                            onPressed: _save,
                            loading: _saving),
                        const SizedBox(height: 12),
                        Center(
                          child: TextLink('Log out',
                              onTap: () => confirmLogout(context)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
