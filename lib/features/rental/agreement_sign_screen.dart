import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../auth/auth_repository.dart';
import 'rental_repository.dart';
import '../../widgets/pavio_fit.dart';

String _formatInr(int amountMinor) => '₹${(amountMinor / 100).toStringAsFixed(0)}';

/// The tenant-initiated e-sign flow (CLO-147-adjacent rental agreement work) — review
/// the agreement's key terms and full clause text in-app, type a full legal name, give
/// explicit consent, and submit. No PDF viewer dependency: the generated PDF (with its
/// signature block and legal disclaimer) is the durable record, retrievable later via
/// the agreement detail; this screen's job is just informed, explicit consent before
/// tenant-service renders and stores that PDF — see rental_repository.dart's
/// signAgreement and tenant-service's POST /tenant/me/agreements/:id/sign.
class AgreementSignScreen extends StatefulWidget {
  const AgreementSignScreen({super.key, required this.agreement, this.authRepository, this.rentalRepository});

  final Agreement agreement;
  final AuthRepository? authRepository;
  final RentalRepository? rentalRepository;

  @override
  State<AgreementSignScreen> createState() => _AgreementSignScreenState();
}

class _AgreementSignScreenState extends State<AgreementSignScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final RentalRepository _rentals = widget.rentalRepository ?? RentalRepository();
  final _nameController = TextEditingController();
  bool _agreed = false;
  bool _submitting = false;

  /// Worded at build time, so it follows a change of language.
  String Function(AppLocalizations)? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _canSubmit => _nameController.text.trim().isNotEmpty && _agreed && !_submitting;

  Future<void> _submit() async {
    // A second tap can arrive before the button has been redrawn as busy.
    if (_submitting) return;
    final signedByName = _nameController.text.trim();
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final session = await _auth.currentSession();
      if (session == null) {
        if (mounted) setState(() => _error = (l10n) => l10n.leaseSessionExpired);
        return;
      }
      await _rentals.signAgreement(session.accessToken, agreementId: widget.agreement.agreementId, signedByName: signedByName);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = (_) => e.message);
    } catch (_) {
      if (mounted) setState(() => _error = (l10n) => l10n.leaseSignFailed);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final agreement = widget.agreement;
    final l10n = context.l10n;
    final clauses = agreement.terms.split('\n').where((line) => line.trim().isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.leaseReviewSign)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PavioSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PavioWholeWords(l10n.leaseAgreementTitle, style: PavioText.h2),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.leaseMonthlyRent, style: PavioText.label.copyWith(color: PavioColors.ink500)),
              const SizedBox(height: PavioSpacing.s4),
              Text(_formatInr(agreement.monthlyRent), style: PavioText.h3),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.leaseSecurityDeposit, style: PavioText.label.copyWith(color: PavioColors.ink500)),
              const SizedBox(height: PavioSpacing.s4),
              Text(_formatInr(agreement.securityDeposit), style: PavioText.h3),
              const SizedBox(height: PavioSpacing.s16),
              Text(l10n.leaseTerm, style: PavioText.label.copyWith(color: PavioColors.ink500)),
              const SizedBox(height: PavioSpacing.s4),
              Text(
                agreement.endDate != null
                    ? l10n.leaseTermRange(agreement.startDate, agreement.endDate!)
                    : l10n.leaseSince(agreement.startDate),
                style: PavioText.body,
              ),
              const SizedBox(height: PavioSpacing.s24),
              Text(l10n.leaseTermsAndConditions, style: PavioText.label.copyWith(color: PavioColors.ink500)),
              const SizedBox(height: PavioSpacing.s8),
              for (var i = 0; i < clauses.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: PavioSpacing.s8),
                  child: Text('${i + 1}. ${clauses[i]}', style: PavioText.body),
                ),
              const SizedBox(height: PavioSpacing.s24),
              Text(l10n.leaseFullName, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              TextField(
                controller: _nameController,
                style: PavioText.body,
                decoration: InputDecoration(hint: PavioHint(l10n.leaseFullNameHint)),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: PavioSpacing.s16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: _agreed,
                    activeColor: PavioColors.ink900,
                    onChanged: _submitting ? null : (v) => setState(() => _agreed = v ?? false),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: PavioSpacing.s12),
                      child: Text(l10n.leaseAgreeConsent, style: PavioText.body),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PavioSpacing.s8),
              Text(
                l10n.leaseSignatureNotice,
                style: PavioText.caption,
              ),
              const SizedBox(height: PavioSpacing.s24),
              PavioPrimaryButton(
                label: l10n.leaseSignSubmit,
                loading: _submitting,
                loadingLabel: l10n.leaseSubmitting,
                onPressed: _canSubmit ? _submit : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: PavioSpacing.s16),
                Text(_error!(l10n), style: PavioText.body.copyWith(color: PavioColors.negativeFg)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
