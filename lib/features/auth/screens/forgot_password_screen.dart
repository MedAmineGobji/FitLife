import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/messages.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_feedback.dart';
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final failure = await context.read<AuthProvider>().sendPasswordReset(
      _email.text,
      Localizations.localeOf(context).languageCode,
    );
    if (!mounted) return;
    if (failure != null) return showAuthFailure(context, failure);
    showMessage(context, context.l10n.forgotSent);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final running = context.watch<AuthProvider>().running;
    return AuthLayout(
      header: AuthHeader(
        title: l10n.forgotTitle,
        subtitle: l10n.forgotSubtitle,
      ),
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
        PrimaryButton(
          label: l10n.forgotButton,
          onPressed: _submit,
          isLoading: running != null,
        ),
      ],
    );
  }
}
