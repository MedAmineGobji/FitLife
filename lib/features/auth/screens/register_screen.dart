import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/buttons.dart';
import '../widgets/auth_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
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
      title: l10n.registerTitle,
      subtitle: l10n.registerSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: l10n.fieldName,
                icon: Icons.person_outline_rounded,
                controller: _name,
                validator: validators.name,
                keyboardType: TextInputType.name,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 14),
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
                validator: validators.newPassword,
                isPassword: true,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 14),
              AppTextField(
                label: l10n.fieldConfirmPassword,
                icon: Icons.lock_outline_rounded,
                controller: _confirmation,
                validator: (value) =>
                    validators.confirmPassword(value, _password.text),
                isPassword: true,
                textInputAction: TextInputAction.done,
                onSubmitted: _submit,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(label: l10n.registerButton, onPressed: _submit),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.registerHaveAccount),
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.loginButton),
            ),
          ],
        ),
      ],
    );
  }
}
