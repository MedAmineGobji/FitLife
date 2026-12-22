import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/buttons.dart';
import '../widgets/auth_layout.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) showAuthUnavailable(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AuthLayout(
      title: l10n.forgotTitle,
      subtitle: l10n.forgotSubtitle,
      children: [
        Form(
          key: _formKey,
          child: AppTextField(
            label: l10n.fieldEmail,
            icon: Icons.mail_outline_rounded,
            controller: _email,
            validator: Validators(l10n).email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onSubmitted: _submit,
          ),
        ),
        const SizedBox(height: 24),
        PrimaryButton(label: l10n.forgotButton, onPressed: _submit),
      ],
    );
  }
}
