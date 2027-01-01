import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_language_picker.dart';
import '../../widgets/pavio_password_field.dart';
import 'auth_repository.dart';
import 'login_screen.dart';
import '../../widgets/pavio_fit.dart';

/// Second half of the forgot-password flow — [ForgotPasswordScreen] pushes here after
/// requesting a reset code. No deep-link handling yet (see auth-service's
/// TENANT_PASSWORD_RESET_URL comment): the renter copies the code out of the email by
/// hand into [_tokenController], same as a one-time-passcode flow. A real `pavio://`
/// link handler can pre-fill this field later without changing anything else here.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.authRepository});

  final AuthRepository? authRepository;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  final _tokenController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String Function(AppLocalizations l10n)? _tokenError;
  String Function(AppLocalizations l10n)? _passwordError;
  String Function(AppLocalizations l10n)? _confirmError;
  bool _submitting = false;

  @override
  void dispose() {
    _tokenController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // Mirrors auth-service's isStrongEnough() exactly, same as signup_screen.dart's own
  // copy — a password that passes here is guaranteed to pass server-side too.
  bool _isStrongPassword(String value) => RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$').hasMatch(value);

  Future<void> _submit() async {
    final token = _tokenController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    setState(() {
      _tokenError = token.isEmpty ? (l10n) => l10n.authEnterResetCode : null;
      _passwordError = _isStrongPassword(password) ? null : (l10n) => l10n.authWeakPassword;
      _confirmError = confirm != password ? (l10n) => l10n.authPasswordMismatch : null;
    });
    if (_tokenError != null || _passwordError != null || _confirmError != null) return;

    setState(() => _submitting = true);
    try {
      await _auth.resetPassword(token: token, newPassword: password);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.authPasswordResetDone)));
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => LoginScreen(authRepository: _auth)), (route) => false);
    } on ApiException catch (e) {
      setState(() {
        if (e.code == 'invalid_token') {
          _tokenError = (l10n) => l10n.authInvalidResetCode;
        } else if (e.code == 'weak_password') {
          _passwordError = (_) => e.message;
        } else {
          _tokenError = (_) => e.message;
        }
      });
    } catch (_) {
      setState(() => _tokenError = (l10n) => l10n.authNetworkError);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.authResetPassword)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(PavioSpacing.s24, PavioSpacing.s8, PavioSpacing.s24, PavioSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: PavioLanguageButton(),
              ),
              const SizedBox(height: PavioSpacing.s8),
              Text(
                l10n.authResetIntro,
                style: PavioText.body.copyWith(color: PavioColors.ink500),
              ),
              const SizedBox(height: PavioSpacing.s24),
              Text(l10n.authResetCode, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              TextField(
                controller: _tokenController,
                style: PavioText.body,
                decoration: InputDecoration(hint: PavioHint(l10n.authResetCodeHint), errorText: _tokenError?.call(l10n)),
              ),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.authNewPassword, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              PavioPasswordField(
                controller: _passwordController,
                autofillHints: const [AutofillHints.newPassword],
                hintText: l10n.authNewPasswordHint,
                errorText: _passwordError?.call(l10n),
              ),
              const SizedBox(height: PavioSpacing.s8),
              Text(l10n.authPasswordRules, style: PavioText.caption),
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
              PavioPrimaryButton(label: l10n.authResetPassword, loading: _submitting, loadingLabel: l10n.authResetting, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
