import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/buttons.dart';
import '../widgets/auth_layout.dart';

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

  void _submit() {
    if (_formKey.currentState!.validate()) showAuthUnavailable(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = Validators(l10n);
    return AuthLayout(
      title: l10n.loginTitle,
      subtitle: l10n.loginSubtitle,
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
        PrimaryButton(label: l10n.loginButton, onPressed: _submit),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(l10n.loginOr, textAlign: TextAlign.center),
        ),
        SecondaryButton(
          label: l10n.loginGoogle,
          icon: Icons.account_circle_outlined,
          onPressed: () => showAuthUnavailable(context),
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
          onPressed: () =>
              Navigator.of(context).pushReplacementNamed(AppRoutes.home),
          icon: const Icon(Icons.explore_outlined),
          label: Text(l10n.demoEnter),
        ),
      ],
    );
  }
}
