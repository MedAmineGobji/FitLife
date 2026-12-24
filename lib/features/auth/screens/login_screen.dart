import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/buttons.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_feedback.dart';
import '../widgets/auth_layout.dart';
import '../widgets/login_hero.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final failure = await context.read<AuthProvider>().signIn(
      _email.text,
      _password.text,
    );
    if (!mounted) return;
    showAuthFailure(context, failure);
  }

  Future<void> _signInWithGoogle() async {
    final failure = await context.read<AuthProvider>().signInWithGoogle();
    if (mounted) showAuthFailure(context, failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = Validators(l10n);
    final running = context.watch<AuthProvider>().running;
    return AuthLayout(
      header: const LoginHero(),
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: l10n.fieldEmail,
                icon: Icons.mail_outline_rounded,
                controller: _email,
                validator: validators.email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: l10n.fieldPassword,
                icon: Icons.lock_outline_rounded,
                controller: _password,
                validator: validators.password,
                isPassword: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: _submit,
              ),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
            child: Text(l10n.loginForgot),
          ),
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: l10n.loginButton,
          onPressed: running == null ? _submit : null,
          isLoading: running == AuthAction.email,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(l10n.loginOr),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        SecondaryButton(
          label: l10n.loginGoogle,
          icon: Icons.account_circle_outlined,
          onPressed: running == null ? _signInWithGoogle : null,
          isLoading: running == AuthAction.google,
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.loginNoAccount),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.register),
              child: Text(l10n.loginCreate),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: running == null
              ? context.read<AuthProvider>().enterDemo
              : null,
          icon: const Icon(Icons.explore_outlined),
          label: Text(l10n.demoEnter),
        ),
      ],
    );
  }
}
