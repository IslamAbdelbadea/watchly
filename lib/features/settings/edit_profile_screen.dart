import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/auth_service.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/press_scale.dart';
import '../../widgets/user_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.name,
    required this.phone,
    required this.about,
    this.avatarPath,
  });

  final String name;
  final String phone;
  final String about;
  final String? avatarPath;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.phone,
  );
  late final TextEditingController _about = TextEditingController(
    text: widget.about,
  );
  late String? _avatar = widget.avatarPath;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _about.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final strings = context.strings;
    setState(() => _saving = true);
    try {
      await AuthService.instance.updateDisplayName(_name.text.trim());
      await AuthService.instance.updateProfile({
        'phone': _phone.text.trim(),
        'about_me': _about.text.trim(),
        if (_avatar != null) 'user_avatar': _avatar,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.t('profile_updated'))));
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.t(authErrorKey(error)))));
    }
  }

  Future<void> _changePassword() async {
    final strings = context.strings;
    final current = TextEditingController();
    final next = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.t('change_password')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: current,
              obscureText: true,
              decoration: InputDecoration(
                labelText: strings.t('current_password'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: next,
              obscureText: true,
              decoration: InputDecoration(labelText: strings.t('new_password')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.t('save')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await AuthService.instance.changePassword(
        currentPassword: current.text,
        newPassword: next.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.t('password_changed'))));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.t(authErrorKey(error)))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final user = AuthService.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(strings.t('edit_profile'))),
      body: GradientBackground(
        glow: false,
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                Center(
                  child: Column(
                    children: [
                      UserAvatar(path: _avatar, name: _name.text, size: 88),
                      const SizedBox(height: 12),
                      Text(
                        strings.t('choose_avatar'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 64,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: kAvatarAssets.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final asset = kAvatarAssets[index];
                            final selected = _avatar == asset;
                            return PressScale(
                              onTap: () => setState(() => _avatar = asset),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.sky
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: UserAvatar(
                                  path: asset,
                                  name: '',
                                  size: 52,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: strings.t('name'),
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) =>
                      (value == null || value.trim().length < 2)
                      ? strings.t('err_name_short')
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: strings.t('phone'),
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _about,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: strings.t('about_me'),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.navyElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.stroke),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.alternate_email_rounded,
                        size: 18,
                        color: AppColors.textLow,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          user?.email ?? '',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (user != null && !user.emailVerified)
                        TextButton(
                          onPressed: () async {
                            try {
                              await AuthService.instance
                                  .sendEmailVerification();
                            } catch (_) {}
                          },
                          child: Text(strings.t('resend_email')),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.ink,
                          ),
                        )
                      : Text(strings.t('save')),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _changePassword,
                  icon: const Icon(Icons.lock_reset_rounded, size: 18),
                  label: Text(strings.t('change_password')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
