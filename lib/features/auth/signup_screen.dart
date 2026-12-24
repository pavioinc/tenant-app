import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_language_picker.dart';
import '../../widgets/pavio_password_field.dart';
import '../home/home_screen.dart';
import 'auth_repository.dart';
import 'login_screen.dart';

/// General, standalone Pavio platform signup for renters — first/last name, email,
/// password, and an optional birthdate, independent of any org/property (see
/// auth_repository.dart). A fresh account starts unconnected; [HomeScreen] prompts the
/// renter to ask their property manager to add them, and connects automatically once
/// that happens. The email-associated-with-your-lease banner below is guidance only —
/// signup itself is deliberately permissive and never blocks on it (see auth-service's
/// tenantAuth.ts).
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, this.authRepository});

  final AuthRepository? authRepository;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _birthdateController = TextEditingController();
  final _passwordController = TextEditingController();
  DateTime? _birthdate;
  String Function(AppLocalizations l10n)? _error;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _birthdateController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String value) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);

  // Mirrors auth-service's isStrongEnough() exactly, so a password that passes here is
  // guaranteed to pass server-side too — matches the hint caption shown below the field.
  bool _isStrongPassword(String value) =>
      RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$').hasMatch(value);

  String _formatBirthdate(DateTime date) =>
      '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';

  String _isoBirthdate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _pickBirthdate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthdate ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _birthdate = picked;
        _birthdateController.text = _formatBirthdate(picked);
      });
    }
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final password = _passwordController.text;

    if (!_isValidEmail(email)) {
      setState(() => _error = (l10n) => l10n.authInvalidEmail);
      return;
    }
    if (firstName.isEmpty) {
      setState(() => _error = (l10n) => l10n.authEnterFirstName);
      return;
    }
    if (lastName.isEmpty) {
      setState(() => _error = (l10n) => l10n.authEnterLastName);
      return;
    }
    if (!_isStrongPassword(password)) {
      setState(() => _error = (l10n) => l10n.authWeakPassword);
      return;
    }

    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      await _auth.signup(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        birthdate: _birthdate == null ? null : _isoBirthdate(_birthdate!),
      );
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => HomeScreen(authRepository: _auth)), (route) => false);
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
      appBar: AppBar(leading: const BackButton(), title: Text(l10n.authCreateAccountTitle)),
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
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(PavioSpacing.s16),
                decoration: BoxDecoration(
                  color: PavioColors.warningTint,
                  border: Border.all(color: PavioColors.warningTintBorder),
                  borderRadius: BorderRadius.circular(PavioRadius.card),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.authLeaseEmailNote,
                      style: PavioText.body.copyWith(color: PavioColors.warningTextOnTint, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: PavioSpacing.s8),
                    Text(
                      l10n.authLeaseEmailWhy,
                      style: PavioText.body.copyWith(color: PavioColors.warningTextOnTint),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PavioSpacing.s24),
              Text(l10n.authLeaseEmail, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                style: PavioText.body,
                decoration: const InputDecoration(hintText: 'example@email.com'), // l10n-ok
              ),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.authFirstName, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              TextField(
                controller: _firstNameController,
                autofillHints: const [AutofillHints.givenName],
                style: PavioText.body,
                decoration: InputDecoration(hintText: l10n.authFirstNameExample, maintainHintSize: false),
              ),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.authLastName, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              TextField(
                controller: _lastNameController,
                autofillHints: const [AutofillHints.familyName],
                style: PavioText.body,
                decoration: InputDecoration(hintText: l10n.authLastNameExample, maintainHintSize: false),
              ),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.authBirthdate, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              TextField(
                readOnly: true,
                onTap: _submitting ? null : _pickBirthdate,
                style: PavioText.body,
                controller: _birthdateController,
                decoration: InputDecoration(
                  hintText: l10n.authBirthdateFormat,
                  maintainHintSize: false,
                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
                ),
              ),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.authPassword, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              PavioPasswordField(
                controller: _passwordController,
                autofillHints: const [AutofillHints.newPassword],
                hintText: l10n.authEnterPasswordHint,
                errorText: _error?.call(l10n),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: PavioSpacing.s8),
              Text(
                l10n.authPasswordRules,
                style: PavioText.caption,
              ),
              const SizedBox(height: PavioSpacing.s24),
              PavioPrimaryButton(label: l10n.authCreateAccount, loading: _submitting, loadingLabel: l10n.authCreating, onPressed: _submit),
              const SizedBox(height: PavioSpacing.s16),
              Center(
                child: TextButton(
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LoginScreen(authRepository: _auth))),
                  child: Text.rich(
                    TextSpan(
                      style: PavioText.body.copyWith(color: PavioColors.ink700),
                      children: [
                        TextSpan(text: '${l10n.authHaveAccount} '),
                        TextSpan(text: l10n.authLogInLink, style: const TextStyle(decoration: TextDecoration.underline)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
