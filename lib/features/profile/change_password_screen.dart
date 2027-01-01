import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_password_field.dart';
import '../auth/auth_repository.dart';
import '../../widgets/pavio_fit.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.authRepository});

  final AuthRepository? authRepository;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  String Function(AppLocalizations l10n)? _currentError;
  String Function(AppLocalizations l10n)? _newError;
  String Function(AppLocalizations l10n)? _confirmError;
  bool _submitting = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final current = _currentController.text;
    final next = _newController.text;
    final confirm = _confirmController.text;

    setState(() {
      _currentError = current.isEmpty ? (l10n) => l10n.profileEnterCurrentPassword : null;
      _newError = next.length < 8 ? (l10n) => l10n.profilePasswordTooShort : null;
      _confirmError = confirm != next ? (l10n) => l10n.authPasswordMismatch : null;
    });
    if (_currentError != null || _newError != null || _confirmError != null) return;

    setState(() => _submitting = true);
    try {
      await _auth.changePassword(currentPassword: current, newPassword: next);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.profilePasswordUpdated)));
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      setState(() {
        if (e.code == 'invalid_password') {
          _currentError = (l10n) => l10n.profileCurrentPasswordWrong;
        } else {
          _currentError = (_) => e.message;
        }
      });
    } catch (_) {
      setState(() => _currentError = (l10n) => l10n.authNetworkError);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.profileChangePassword)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PavioSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.profileCurrentPassword, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              PavioPasswordField(
                controller: _currentController,
                autofillHints: const [AutofillHints.password],
                hintText: l10n.profileCurrentPasswordHint,
                errorText: _currentError?.call(l10n),
              ),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.authNewPassword, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              PavioPasswordField(
                controller: _newController,
                autofillHints: const [AutofillHints.newPassword],
                hintText: l10n.profilePasswordMinHint,
                errorText: _newError?.call(l10n),
              ),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.authConfirmNewPassword, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              PavioPasswordField(
                controller: _confirmController,
                autofillHints: const [AutofillHints.newPassword],
                hintText: l10n.authReenterPasswordHint,
                errorText: _confirmError?.call(l10n),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: PavioSpacing.s24),
              PavioPrimaryButton(label: l10n.profileUpdatePassword, loading: _submitting, loadingLabel: l10n.profileUpdating, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
