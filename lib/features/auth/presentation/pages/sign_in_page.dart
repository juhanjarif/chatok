import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_shell.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return context.l10n.errorEmailRequired;
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 6) return context.l10n.errorPasswordShort;
    return null;
  }

  void _fillDemoAccount() {
    _emailController.text = 'demo@chatok.app';
    _passwordController.text = 'demo123';
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(sessionProvider.notifier)
        .signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
    if (!mounted) return;
    context.go('/fields');
  }

  Future<void> _continueAsGuest() async {
    await ref.read(sessionProvider.notifier).continueAsGuest();
    if (!mounted) return;
    context.go('/fields');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = ref.watch(sessionProvider.select((state) => state.busy));

    return AuthShell(
      title: l10n.welcomeBack,
      subtitle: l10n.signInSubtitle,
      backRoute: '/onboarding',
      content: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: l10n.email,
                controller: _emailController,
                hint: l10n.emailHint,
                prefixIcon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                enabled: !busy,
                validator: _validateEmail,
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: l10n.password,
                controller: _passwordController,
                hint: l10n.passwordHint,
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                enabled: !busy,
                validator: _validatePassword,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 19,
                    color: AppColors.inkFaint,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: busy ? null : _fillDemoAccount,
                  child: Text(l10n.demoAccount),
                ),
              ),
              const SizedBox(height: 4),
              AppButton(
                label: l10n.signIn,
                icon: Icons.login_rounded,
                isLoading: busy,
                onPressed: busy ? null : _submit,
              ),
            ],
          ),
        ),
      ],
      footer: Column(
        children: [
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  l10n.or,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: l10n.continueAsGuest,
            icon: Icons.person_outline_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: busy ? null : _continueAsGuest,
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.noAccount,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              TextButton(
                onPressed: busy ? null : () => context.go('/sign-up'),
                child: Text(l10n.signUp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
