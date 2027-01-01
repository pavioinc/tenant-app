import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/cache_store.dart';
import '../../core/cached_fetch.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_menu_row.dart';
import '../../widgets/pavio_skeleton.dart';
import '../../widgets/pavio_stale_banner.dart';
import '../auth/auth_repository.dart';
import '../kyc/kyc_repository.dart';
import '../kyc/kyc_screen.dart';
import 'change_password_screen.dart';
import 'profile_repository.dart';
import '../../widgets/pavio_fit.dart';

/// UserScreen's "Account Details" row — the identity/editable-contact half of what used
/// to be the single ProfileScreen (see 2026-08-27 redesign). Name and account email stay
/// manager/signup-set; phone and permanent address are self-editable, same scope call as
/// before. Emergency contact and language moved to their own destinations off UserScreen
/// (EmergencyContactsScreen, and an inline picker) so this screen doesn't re-show them.
class AccountDetailsScreen extends StatefulWidget {
  const AccountDetailsScreen({
    super.key,
    this.authRepository,
    this.profileRepository,
    this.kycRepository,
    this.cacheStore,
  });

  final AuthRepository? authRepository;
  final ProfileRepository? profileRepository;
  final KycRepository? kycRepository;
  final CacheStore? cacheStore;

  @override
  State<AccountDetailsScreen> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<AccountDetailsScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final ProfileRepository _profiles =
      widget.profileRepository ?? ProfileRepository();
  late final KycRepository _kyc = widget.kycRepository ?? KycRepository();
  late final CacheStore _cache = widget.cacheStore ?? const SecureCacheStore();
  final _phoneController = TextEditingController();
  final _permanentAddressController = TextEditingController();

  String? _token;
  String? _residentId;
  TenantProfile? _profile;
  bool _loading = true;
  bool _saving = false;
  bool _stale = false;
  DateTime? _lastSyncedAt;
  String Function(AppLocalizations l10n)? _error;
  KycStatus? _kycStatus;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _permanentAddressController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = await _auth.currentSession();
      if (session == null) throw StateError('no active session');
      _token = session.accessToken;
      _residentId = session.user.userId;
      final result = await fetchWithCache<TenantProfile>(
        cache: _cache,
        residentId: _residentId!,
        cacheKey: 'profile',
        fetchNetwork: () => _profiles.fetch(_token!),
        toJson: (p) => p.toJson(),
        fromJson: (json) =>
            TenantProfile.fromJson(json as Map<String, dynamic>),
      );
      if (!mounted) return;
      setState(() {
        _profile = result.data;
        _stale = result.stale;
        _lastSyncedAt = result.lastSyncedAt;
        _phoneController.text = result.data.phone;
        _permanentAddressController.text = result.data.permanentAddress ?? '';
      });
      _loadKycStatus();
    } on ApiException catch (e) {
      setState(() => _error = (_) => e.message);
    } catch (_) {
      setState(() => _error = (l10n) => l10n.profileLoadFailedRetry);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Fire-and-forget, same rationale as the old ProfileScreen's version: a failure here
  /// just leaves the identity-verification section showing "Not verified" instead of
  /// blocking the rest of the screen from loading.
  Future<void> _loadKycStatus() async {
    if (_token == null) return;
    try {
      final status = await _kyc.status(_token!);
      if (!mounted) return;
      setState(() => _kycStatus = status);
    } catch (_) {
      // Non-fatal — see comment above.
    }
  }

  Future<void> _openKyc() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KycScreen(authRepository: _auth, kycRepository: _kyc),
      ),
    );
    // Reload however it was left: the screen may have found verification unavailable.
    _loadKycStatus();
  }

  /// Hidden where the property does not offer Aadhaar verification, unless this resident
  /// is already verified.
  bool get _showKycSection {
    final kyc = _kycStatus;
    return kyc == null || kyc.available || kyc.isVerified;
  }

  String? _nullIfEmpty(String text) => text.trim().isEmpty ? null : text.trim();

  Future<void> _save() async {
    if (_token == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await _profiles.update(
        _token!,
        phone: _phoneController.text.trim(),
        permanentAddress: _nullIfEmpty(_permanentAddressController.text),
      );
      if (!mounted) return;
      setState(() => _profile = updated);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.profileDetailsSaved)));
    } on ApiException catch (e) {
      setState(() => _error = (_) => e.message);
    } catch (_) {
      setState(() => _error = (l10n) => l10n.profileSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.profileAccountDetails)),
      body: SafeArea(
        child: _loading
            ? const _AccountDetailsLoadingSkeleton()
            : _profile == null
            ? _ErrorState(
                message: _error?.call(l10n) ?? l10n.profileLoadFailed,
                onRetry: _load,
              )
            : Column(
                children: [
                  if (_stale)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        PavioSpacing.s24,
                        PavioSpacing.s24,
                        PavioSpacing.s24,
                        0,
                      ),
                      child: PavioStaleBanner(
                        lastSyncedAt: _lastSyncedAt,
                        onRetry: _load,
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(PavioSpacing.s24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.profileName, style: PavioText.label),
                          const SizedBox(height: PavioSpacing.s8),
                          Text(_profile!.name, style: PavioText.body),
                          const SizedBox(height: PavioSpacing.s24),
                          Text(l10n.authEmail, style: PavioText.label),
                          const SizedBox(height: PavioSpacing.s8),
                          Text(
                            _profile!.email ?? l10n.profileNoEmail,
                            style: PavioText.body.copyWith(
                              color: PavioColors.ink500,
                            ),
                          ),
                          if (_profile!.propertyName != null) ...[
                            const SizedBox(height: PavioSpacing.s24),
                            Text(l10n.profileProperty, style: PavioText.label),
                            const SizedBox(height: PavioSpacing.s8),
                            Text(
                              [
                                _profile!.propertyName,
                                _profile!.propertyCity,
                              ].whereType<String>().join(', '),
                              style: PavioText.body.copyWith(
                                color: PavioColors.ink500,
                              ),
                            ),
                            if (_profile!.propertyAddress != null)
                              Text(
                                _profile!.propertyAddress!,
                                style: PavioText.bodySmall.copyWith(
                                  color: PavioColors.ink500,
                                ),
                              ),
                          ],
                          const SizedBox(height: PavioSpacing.s24),
                          Text(l10n.profilePhone, style: PavioText.label),
                          const SizedBox(height: PavioSpacing.s8),
                          TextField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            style: PavioText.body,
                          ),
                          const SizedBox(height: PavioSpacing.s24),
                          Text(
                            l10n.profilePermanentAddress,
                            style: PavioText.label,
                          ),
                          const SizedBox(height: PavioSpacing.s8),
                          TextField(
                            controller: _permanentAddressController,
                            style: PavioText.body,
                            minLines: 2,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: l10n.profileOptional,
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: PavioSpacing.s16),
                            Text(
                              _error!(l10n),
                              style: PavioText.body.copyWith(
                                color: PavioColors.negativeFg,
                              ),
                            ),
                          ],
                          const SizedBox(height: PavioSpacing.s24),
                          PavioPrimaryButton(
                            label: l10n.commonSave,
                            loading: _saving,
                            loadingLabel: l10n.profileSaving,
                            onPressed: _save,
                          ),
                          const SizedBox(height: PavioSpacing.s32),
                          PavioMenuRow(
                            icon: Icons.lock_outline,
                            label: l10n.profileChangePassword,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ChangePasswordScreen(authRepository: _auth),
                              ),
                            ),
                          ),
                          if (_showKycSection) ...[
                            const SizedBox(height: PavioSpacing.s32),
                            Text(
                              l10n.profileIdentityVerification,
                              style: PavioText.label,
                            ),
                            const SizedBox(height: PavioSpacing.s8),
                            _KycStatusCard(
                              status: _kycStatus,
                              onVerify: _openKyc,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Mirrors the loaded form's real shape (doc option "1l") — label/value pairs, the two
/// editable fields, Save, Change password, and the identity-verification card, in the
/// exact order the real content renders, replacing the old
/// `Center(child: CircularProgressIndicator())`.
class _AccountDetailsLoadingSkeleton extends StatelessWidget {
  const _AccountDetailsLoadingSkeleton();

  static Widget _labeled(double labelWidth, Widget value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PavioSkeleton(width: labelWidth, height: 11),
      const SizedBox(height: PavioSpacing.s8),
      value,
    ],
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(PavioSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _labeled(40, const PavioSkeleton(width: 150, height: 15)),
          const SizedBox(height: PavioSpacing.s24),
          _labeled(40, const PavioSkeleton(width: 180, height: 15)),
          const SizedBox(height: PavioSpacing.s24),
          _labeled(
            48,
            const PavioSkeleton(height: 52, borderRadius: PavioRadius.input),
          ),
          const SizedBox(height: PavioSpacing.s24),
          _labeled(
            140,
            const PavioSkeleton(height: 80, borderRadius: PavioRadius.input),
          ),
          const SizedBox(height: PavioSpacing.s24),
          const PavioSkeleton(height: 52, borderRadius: PavioRadius.button),
          const SizedBox(height: PavioSpacing.s32),
          const PavioSkeleton(height: 52, borderRadius: PavioRadius.card),
          const SizedBox(height: PavioSpacing.s32),
          _labeled(
            140,
            const PavioSkeleton(height: 70, borderRadius: PavioRadius.card),
          ),
        ],
      ),
    );
  }
}

class _KycStatusCard extends StatelessWidget {
  const _KycStatusCard({required this.status, required this.onVerify});

  final KycStatus? status;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final verified = status?.isVerified ?? false;
    final (label, fg, tint, border) = switch (status?.status) {
      'verified' => (
        l10n.profileVerified,
        PavioColors.positiveTextOnTint,
        PavioColors.positiveTint,
        PavioColors.positiveTintBorder,
      ),
      'pending' => (
        l10n.profileVerificationInProgress,
        PavioColors.warningTextOnTint,
        PavioColors.warningTint,
        PavioColors.warningTintBorder,
      ),
      'failed' => (
        l10n.profileVerificationFailed,
        PavioColors.negativeTextOnTint,
        PavioColors.negativeTint,
        PavioColors.negativeTintBorder,
      ),
      'expired' => (
        l10n.profileOtpExpired,
        PavioColors.negativeTextOnTint,
        PavioColors.negativeTint,
        PavioColors.negativeTintBorder,
      ),
      _ => (
        l10n.profileNotVerified,
        PavioColors.offlineTextOnTint,
        PavioColors.offlineTint,
        PavioColors.offlineTintBorder,
      ),
    };
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: PavioText.body.copyWith(
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (verified && status?.aadhaarLast4 != null) ...[
          const SizedBox(height: PavioSpacing.s4),
          Text(
            'Aadhaar •••• ${status!.aadhaarLast4}', // l10n-ok
            style: PavioText.bodySmall.copyWith(color: fg),
          ),
        ],
      ],
    );
    final verify = verified
        ? null
        : TextButton(
            onPressed: onVerify,
            child: Text(l10n.profileVerifyNow, textAlign: TextAlign.center),
          );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(PavioSpacing.s16),
      decoration: BoxDecoration(
        color: tint,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(PavioRadius.card),
      ),
      // English always has room for the button beside the status. In the other languages it goes
      // under the status where the two do not fit side by side.
      child: l10n.localeName == 'en'
          ? Row(
              children: [
                Expanded(child: words),
                if (verify != null)
                  // A long label wraps here instead of pushing past the card.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: verify,
                  ),
              ],
            )
          : Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [words, ?verify],
            ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: PavioText.body.copyWith(color: PavioColors.ink500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: PavioSpacing.s16),
            TextButton(
              onPressed: onRetry,
              child: Text(context.l10n.profileTryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
