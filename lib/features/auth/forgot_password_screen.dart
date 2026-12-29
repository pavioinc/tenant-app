import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_language_picker.dart';
import 'auth_repository.dart';
import 'reset_password_screen.dart';
import '../../widgets/pavio_fit.dart';

/// First half of the forgot-password flow, reached from LoginScreen — see
/// ResetPasswordScreen for the code-entry half. auth-service's POST /password/forgot
/// always responds 200 regardless of whether the email matches an account (no
/// enumeration — see its own doc comment) and even once rate-limited, so a caught
/// [ApiException]/network failure here only ever means the request never reached the
/// server at all — worth a real error and staying put, not silently moving on.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.authRepository});

  final AuthRepository? authRepository;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  final _emailController = TextEditingController();
  String Function(AppLocalizations l10n)? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String value) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() => _error = (l10n) => l10n.authInvalidEmail);
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      await _auth.requestPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.authResetCodeSent)));
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResetPasswordScreen(authRepository: _auth)));
    } on ApiException catch (e) {
      setState(() => _error = (_) => e.message);
    } catch (_) {
      setState(() => _error = (l10n) => l10n.authNetworkError);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.authForgotPasswordTitle)),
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
                l10n.authForgotIntro,
                style: PavioText.body.copyWith(color: PavioColors.ink500),
              ),
              const SizedBox(height: PavioSpacing.s24),
              Text(l10n.authEmail, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                style: PavioText.body,
                decoration: InputDecoration(hintText: 'you@example.com', errorText: _error?.call(l10n)), // l10n-ok
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: PavioSpacing.s24),
              PavioPrimaryButton(label: l10n.authSendResetCode, loading: _submitting, loadingLabel: l10n.authSending, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
