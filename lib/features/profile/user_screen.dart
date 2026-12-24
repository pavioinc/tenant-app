import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/api_client.dart';
import '../../core/cache_store.dart';
import '../../core/cached_fetch.dart';
import '../../core/session_store.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_language_picker.dart';
import '../../widgets/pavio_menu_row.dart';
import '../../widgets/pavio_skeleton.dart';
import '../../widgets/pavio_stale_banner.dart';
import '../auth/auth_repository.dart';
import '../auth/login_screen.dart';
import '../kyc/kyc_repository.dart';
import 'account_details_screen.dart';
import 'app_feedback_screen.dart';
import 'emergency_contacts_screen.dart';
import 'legal_screens.dart';
import 'notifications_screen.dart';
import 'profile_repository.dart';

/// Reached from HomeScreen's header person icon (2026-08-27 redesign, replacing the old
/// ProfileScreen/SettingsScreen split) — one menu for identity, property, and app-level
/// settings, matching the reference design's "The Aire" resident-app user page. Everything
/// that used to be inline on ProfileScreen (edit phone/address, emergency contact, KYC) now
/// lives behind its own row/sub-screen; this screen itself only reads the profile, it never
/// edits it directly (except language, which the design shows inline).
class UserScreen extends StatefulWidget {
  const UserScreen({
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
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final ProfileRepository _profiles =
      widget.profileRepository ?? ProfileRepository();
  late final KycRepository _kyc = widget.kycRepository ?? KycRepository();
  // Same store/key as AccountDetailsScreen and EmergencyContactsScreen — one cached copy of
  // the tenant-self resource, not a per-screen fork of it. Secure, not SharedPreferences:
  // the cached payload carries PII (see cache_store.dart's SecureCacheStore doc).
  late final CacheStore _cache = widget.cacheStore ?? const SecureCacheStore();

  String? _token;
  TenantUser? _user;
  TenantProfile? _profile;
  bool _loading = true;
  bool _stale = false;
  DateTime? _lastSyncedAt;
  String Function(AppLocalizations l10n)? _error;
  bool _propertyExpanded = false;
  PackageInfo? _packageInfo;
  KycStatus? _kycStatus;

  @override
  void initState() {
    super.initState();
    _load();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() => _packageInfo = info);
    } catch (_) {
      // Non-fatal — the footer just stays blank.
    }
  }

  String? _versionLabel(AppLocalizations l10n) {
    final info = _packageInfo;
    if (info == null) return null;
    return l10n.profileVersion(info.version, info.buildNumber);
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
      _user = session.user;
      if (!session.user.connected) {
        // Nothing to fetch yet — tenant-service's tenant-self routes all require org
        // context, and a renter who hasn't been linked to a property by a manager has
        // no org_id/tenant_id at all (see auth-service's userResponse()). Attempting
        // this call would just surface a raw "missing_org_context" 400. Show the
        // reduced pre-connection view instead of an unrecoverable error state.
        return;
      }
      final result = await fetchWithCache<TenantProfile>(
        cache: _cache,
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

  /// Fire-and-forget, same rationale as AccountDetailsScreen's: a failure here just
  /// leaves the Account Details row without a status badge instead of blocking the rest
  /// of this screen from loading.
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

  Future<void> _pickLanguage() async {
    final profile = _profile;
    if (profile == null || _token == null) return;
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(PavioSpacing.s16),
              child: Text(
                context.l10n.profilePreferredLanguage,
                style: PavioText.h3,
              ),
            ),
            for (final code in supportedLanguages)
              ListTile(
                title: Text(languageName(code, context.l10n)),
                trailing: code == profile.language
                    ? const Icon(Icons.check, color: PavioColors.primary700)
                    : null,
                onTap: () => Navigator.of(context).pop(code),
              ),
          ],
        ),
      ),
    );
    if (selected == null || selected == profile.language) return;
    try {
      final updated = await _profiles.update(_token!, language: selected);
      if (!mounted) return;
      setState(() => _profile = updated);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileLanguageUpdateFailed)),
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.profileSignOutTitle),
        content: Text(context.l10n.profileSignOutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.profileSignOut),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _auth.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileAccountTitle)),
      body: SafeArea(
        child: _loading
            ? const _UserScreenLoadingSkeleton()
            : (_user != null && !_user!.connected)
            ? _UnconnectedAccountView(
                user: _user!,
                appVersion: _versionLabel(l10n),
                onSignOut: _confirmSignOut,
              )
            : _profile == null
            ? _ErrorState(
                message: _error?.call(l10n) ?? l10n.profileLoadFailed,
                onRetry: _load,
                // The app language is kept on this phone, so it can still be changed offline.
                footer: const _AppLanguageRow(),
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
                    child: RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(PavioSpacing.s24),
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  _profile!.name,
                                  style: PavioText.h2,
                                ),
                              ),
                              InkWell(
                                key: const Key('user-avatar'),
                                borderRadius: BorderRadius.circular(
                                  PavioRadius.pill,
                                ),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => AccountDetailsScreen(
                                      authRepository: _auth,
                                    ),
                                  ),
                                ),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                    color: PavioColors.primary50,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.person_outline,
                                    color: PavioColors.primary700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: PavioSpacing.s24),
                          _PropertyRow(
                            profile: _profile!,
                            expanded: _propertyExpanded,
                            onTap: () => setState(
                              () => _propertyExpanded = !_propertyExpanded,
                            ),
                          ),
                          const SizedBox(height: PavioSpacing.s24),
                          // Grouped into three cards (2026-08-31, doc option "1i") — the old
                          // flat list of eight identical rows had a real Identity/Preferences/
                          // Legal structure that only showed up as a single extra gap before
                          // "Privacy Policy"; every other boundary looked the same.
                          PavioMenuGroupCard(
                            title: l10n.profileSectionProfile,
                            children: [
                              PavioMenuRow(
                                icon: Icons.badge_outlined,
                                label: l10n.profileAccountDetails,
                                showCard: false,
                                trailing: _KycBadge(status: _kycStatus),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => AccountDetailsScreen(
                                      authRepository: _auth,
                                    ),
                                  ),
                                ),
                              ),
                              PavioMenuRow(
                                icon: Icons.emergency_outlined,
                                label: l10n.profileEmergencyContacts,
                                showCard: false,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => EmergencyContactsScreen(
                                      authRepository: _auth,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: PavioSpacing.s16),
                          PavioMenuGroupCard(
                            title: l10n.profileSectionPreferences,
                            children: [
                              const _AppLanguageRow(showCard: false),
                              PavioMenuRow(
                                icon: Icons.notifications_outlined,
                                label: l10n.profileNotifications,
                                showCard: false,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const NotificationsScreen(),
                                  ),
                                ),
                              ),
                              PavioMenuRow(
                                icon: Icons.language_outlined,
                                label: l10n.profileLanguageRow(
                                  languageName(_profile!.language, l10n),
                                ),
                                trailing: const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: PavioColors.ink500,
                                ),
                                showCard: false,
                                onTap: _pickLanguage,
                              ),
                              PavioMenuRow(
                                icon: Icons.feedback_outlined,
                                label: l10n.profileAppFeedback,
                                showCard: false,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const AppFeedbackScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: PavioSpacing.s16),
                          PavioMenuGroupCard(
                            title: l10n.profileSectionLegal,
                            children: [
                              PavioMenuRow(
                                icon: Icons.privacy_tip_outlined,
                                label: l10n.profilePrivacyPolicy,
                                showCard: false,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const PrivacyPolicyScreen(),
                                  ),
                                ),
                              ),
                              PavioMenuRow(
                                icon: Icons.description_outlined,
                                label: l10n.profileTerms,
                                showCard: false,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const TermsScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: PavioSpacing.s16),
                          PavioMenuRow(
                            icon: Icons.logout,
                            label: l10n.profileSignOutRow,
                            iconColor: PavioColors.negativeFg,
                            labelColor: PavioColors.negativeFg,
                            trailing: const SizedBox.shrink(),
                            onTap: _confirmSignOut,
                          ),
                          if (_packageInfo != null) ...[
                            const SizedBox(height: PavioSpacing.s24),
                            Center(
                              child: Text(
                                _versionLabel(l10n)!,
                                style: PavioText.caption,
                              ),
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

/// Shown instead of the full profile for a renter who hasn't been linked to a property
/// yet (see the early return in `_UserScreenState._load()`). Account Details, Emergency
/// Contacts, and the property row all need a tenant_id/org_id that doesn't exist until a
/// manager connects them, so this view only offers what's actually available pre-connection:
/// the name/email already on the account, and Sign Out.
class _UnconnectedAccountView extends StatelessWidget {
  const _UnconnectedAccountView({
    required this.user,
    required this.appVersion,
    required this.onSignOut,
  });

  final TenantUser user;
  final String? appVersion;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(PavioSpacing.s24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: PavioColors.primary50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline,
                color: PavioColors.primary700,
              ),
            ),
            const SizedBox(width: PavioSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: PavioText.h3),
                  if (user.email != null)
                    Text(
                      user.email!,
                      style: PavioText.bodySmall.copyWith(
                        color: PavioColors.ink500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: PavioSpacing.s24),
        Container(
          padding: const EdgeInsets.all(PavioSpacing.s16),
          decoration: BoxDecoration(
            color: PavioColors.infoTint,
            borderRadius: BorderRadius.circular(PavioRadius.card),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 20,
                color: PavioColors.infoTextOnTint,
              ),
              const SizedBox(width: PavioSpacing.s12),
              Expanded(
                child: Text(
                  context.l10n.profileUnconnected,
                  style: PavioText.body.copyWith(
                    color: PavioColors.infoTextOnTint,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PavioSpacing.s24),
        const _AppLanguageRow(),
        const SizedBox(height: PavioSpacing.s16),
        PavioMenuRow(
          icon: Icons.logout,
          label: context.l10n.profileSignOutRow,
          iconColor: PavioColors.negativeFg,
          labelColor: PavioColors.negativeFg,
          trailing: const SizedBox.shrink(),
          onTap: onSignOut,
        ),
        if (appVersion != null) ...[
          const SizedBox(height: PavioSpacing.s24),
          Center(child: Text(appVersion!, style: PavioText.caption)),
        ],
      ],
    );
  }
}

/// Mirrors the loaded menu's real shape (doc option "1l") — name row, property card, and
/// three menu group cards, in the same layout `build()` renders once the profile fetch
/// resolves, replacing the old `Center(child: CircularProgressIndicator())`.
class _UserScreenLoadingSkeleton extends StatelessWidget {
  const _UserScreenLoadingSkeleton();

  static Widget _rowSkeleton() => const Padding(
    padding: EdgeInsets.symmetric(
      horizontal: PavioSpacing.s16,
      vertical: PavioSpacing.s16,
    ),
    child: Row(
      children: [
        PavioSkeleton.circle(size: 22),
        SizedBox(width: PavioSpacing.s16),
        PavioSkeleton(width: 120, height: 15),
      ],
    ),
  );

  static Widget _groupCard(int rowCount) => Container(
    decoration: BoxDecoration(
      color: PavioColors.white,
      border: Border.all(color: PavioColors.line),
      borderRadius: BorderRadius.circular(PavioRadius.card),
    ),
    child: Column(
      children: [
        for (var i = 0; i < rowCount; i++) ...[
          _rowSkeleton(),
          if (i != rowCount - 1) const Divider(height: 1),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(PavioSpacing.s24),
      children: [
        Row(
          children: [
            const PavioSkeleton(width: 160, height: 22),
            const Spacer(),
            const PavioSkeleton.circle(size: 40),
          ],
        ),
        const SizedBox(height: PavioSpacing.s24),
        const PavioSkeleton(height: 76, borderRadius: PavioRadius.card),
        const SizedBox(height: PavioSpacing.s24),
        _groupCard(2),
        const SizedBox(height: PavioSpacing.s16),
        _groupCard(4),
        const SizedBox(height: PavioSpacing.s16),
        _groupCard(2),
      ],
    );
  }
}

/// The language the app is shown in on this phone. Not the preferred language above it, which the
/// server keeps for the messages it sends.
class _AppLanguageRow extends StatelessWidget {
  const _AppLanguageRow({this.showCard = true});

  final bool showCard;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLanguage.instance,
      builder: (context, _, _) => PavioMenuRow(
        icon: Icons.translate,
        label: context.l10n.languageLabel,
        showCard: showCard,
        trailing: Text(
          AppLanguage.instance.option.name,
          style: PavioText.bodySmall.copyWith(color: PavioColors.ink500),
        ),
        onTap: () => showLanguagePicker(context),
      ),
    );
  }
}

String _kycBadgeLabel(String? status, AppLocalizations l10n) =>
    switch (status) {
      'verified' => l10n.profileVerified,
      'pending' => l10n.profilePending,
      'failed' || 'expired' => l10n.profileActionNeeded,
      _ => l10n.profileNotVerified,
    };

/// Compact status pill on the "Account Details" row (doc option "1i": "surface KYC
/// status on the row") — the full explanation/"Verify now" action still lives on
/// AccountDetailsScreen's own `_KycStatusCard`; this just answers "do I need to go in
/// there?" without opening the row.
class _KycBadge extends StatelessWidget {
  const _KycBadge({required this.status});

  final KycStatus? status;

  @override
  Widget build(BuildContext context) {
    // No pill where the property does not offer verification: there is nothing for the
    // resident to go and do. A verified resident still sees "Verified".
    final kyc = status;
    if (kyc != null && !kyc.available && !kyc.isVerified) {
      return const Icon(Icons.chevron_right, color: PavioColors.ink500);
    }
    final (fg, tint) = switch (status?.status) {
      'verified' => (PavioColors.positiveTextOnTint, PavioColors.positiveTint),
      'pending' => (PavioColors.warningTextOnTint, PavioColors.warningTint),
      'failed' ||
      'expired' => (PavioColors.negativeTextOnTint, PavioColors.negativeTint),
      _ => (PavioColors.offlineTextOnTint, PavioColors.offlineTint),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          // A long word in another language wraps instead of squeezing the row's label.
          constraints: const BoxConstraints(maxWidth: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(PavioRadius.pill),
          ),
          child: Text(
            _kycBadgeLabel(status?.status, context.l10n),
            style: PavioText.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: PavioSpacing.s8),
        const Icon(Icons.chevron_right, color: PavioColors.ink500),
      ],
    );
  }
}

/// The reference design shows a chevron suggesting a property switcher, but tenant-service
/// only ever returns one property per tenant today (no multi-property/switch API exists) —
/// see the 2026-08-27 investigation. The chevron here instead expands/collapses the full
/// property address, which is real data this screen already has.
class _PropertyRow extends StatelessWidget {
  const _PropertyRow({
    required this.profile,
    required this.expanded,
    required this.onTap,
  });

  final TenantProfile profile;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasAddress =
        profile.propertyAddress != null && profile.propertyAddress!.isNotEmpty;
    return InkWell(
      onTap: hasAddress ? onTap : null,
      borderRadius: BorderRadius.circular(PavioRadius.card),
      child: Container(
        padding: const EdgeInsets.all(PavioSpacing.s16),
        decoration: BoxDecoration(
          color: PavioColors.white,
          border: Border.all(color: PavioColors.line),
          borderRadius: BorderRadius.circular(PavioRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.propertyName ?? context.l10n.profileNoProperty,
                        style: PavioText.h3,
                      ),
                      if (profile.propertyCity != null) ...[
                        const SizedBox(height: PavioSpacing.s4),
                        Text(
                          profile.propertyCity!,
                          style: PavioText.bodySmall.copyWith(
                            color: PavioColors.ink500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (hasAddress)
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: PavioColors.ink500,
                  ),
              ],
            ),
            if (expanded && hasAddress) ...[
              const SizedBox(height: PavioSpacing.s12),
              const Divider(height: 1),
              const SizedBox(height: PavioSpacing.s12),
              Text(
                profile.propertyAddress!,
                style: PavioText.body.copyWith(color: PavioColors.ink700),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
    this.footer,
  });

  final String message;
  final VoidCallback onRetry;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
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
            if (footer != null) ...[
              const SizedBox(height: PavioSpacing.s24),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
