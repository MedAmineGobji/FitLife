import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/number_input.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/messages.dart';
import '../../../data/repositories/data_exception.dart';
import '../../../data/repositories/user_record_repository.dart';
import '../providers/profile_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _profile = context.read<ProfileProvider>().profile;
  late final _name = TextEditingController(text: _profile?.displayName);
  late final _height = TextEditingController(
    text: formatDecimal(_profile?.heightCm),
  );
  late final _weight = TextEditingController(
    text: formatDecimal(_profile?.weightKg),
  );
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final profile = _profile;
    if (_saving || profile == null || !_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    final l10n = context.l10n;
    String message;
    var saved = false;
    try {
      final result = await context.read<ProfileProvider>().save(
        profile.withDetails(
          displayName: _name.text.trim(),
          heightCm: parseDecimal(_height.text),
          weightKg: parseDecimal(_weight.text),
        ),
      );
      saved = true;
      message = result == SaveResult.saved
          ? l10n.profileSaved
          : l10n.savedOffline;
    } on DataException catch (error) {
      debugPrint('EditProfileScreen : $error');
      message = l10n.dataFailure(error.failure);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    showMessage(context, message);
    if (saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = Validators(l10n);
    const number = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileEdit)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          children: [
            AppTextField(
              label: l10n.fieldName,
              icon: Icons.person_outline_rounded,
              controller: _name,
              validator: validators.name,
              keyboardType: TextInputType.name,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: l10n.fieldHeight,
              icon: Icons.height_rounded,
              controller: _height,
              validator: validators.height,
              keyboardType: number,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: l10n.fieldWeight,
              icon: Icons.monitor_weight_outlined,
              controller: _weight,
              validator: validators.weight,
              keyboardType: number,
              textInputAction: TextInputAction.done,
              onSubmitted: _save,
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: l10n.actionSave,
              onPressed: _save,
              isLoading: _saving,
            ),
          ],
        ),
      ),
    );
  }
}
