import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/cache_store.dart';
import '../../core/cached_fetch.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_skeleton.dart';
import '../../widgets/pavio_stale_banner.dart';
import '../auth/auth_repository.dart';
import 'emergency_contacts_repository.dart';
import '../../widgets/pavio_fit.dart';

/// UserScreen's "Emergency Contacts" row (2026-08-27 redesign) — a real add/update/delete
/// list backed by tenant-service's `/tenant/me/emergency-contacts`, replacing the old
/// single-contact form built against tenants.emergency_contact_*. Same list/add/delete
/// shape as VehiclesScreen, plus an edit path the vehicle screen doesn't need.
class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({
    super.key,
    this.authRepository,
    this.emergencyContactsRepository,
    this.cacheStore,
  });

  final AuthRepository? authRepository;
  final EmergencyContactsRepository? emergencyContactsRepository;
  final CacheStore? cacheStore;

  @override
  State<EmergencyContactsScreen> createState() =>
      _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final EmergencyContactsRepository _contacts =
      widget.emergencyContactsRepository ?? EmergencyContactsRepository();
  // Secure, not SharedPreferences — same PII reasoning as the old single-contact cache
  // entry this replaces (see cache_store.dart's SecureCacheStore doc).
  late final CacheStore _cache = widget.cacheStore ?? const SecureCacheStore();

  String? _token;
  String? _residentId;
  List<EmergencyContact> _items = [];
  bool _loading = true;
  /// A delete or a change of primary contact is on its way.
  bool _busy = false;
  bool _stale = false;
  DateTime? _lastSyncedAt;
  String Function(AppLocalizations l10n)? _error;

  @override
  void initState() {
    super.initState();
    _load();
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
      final result = await fetchWithCache<List<EmergencyContact>>(
        cache: _cache,
        residentId: _residentId!,
        cacheKey: 'emergency_contacts',
        fetchNetwork: () => _contacts.list(_token!),
        toJson: (items) => items.map((c) => c.toJson()).toList(),
        fromJson: (json) => (json as List)
            .map((c) => EmergencyContact.fromJson(c as Map<String, dynamic>))
            .toList(),
      );
      if (!mounted) return;
      setState(() {
        _items = result.data;
        _stale = result.stale;
        _lastSyncedAt = result.lastSyncedAt;
      });
    } on ApiException catch (e) {
      setState(() => _error = (_) => e.message);
    } catch (_) {
      setState(() => _error = (l10n) => l10n.profileContactsLoadFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(EmergencyContact contact) async {
    if (_token == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _contacts.delete(_token!, contact.contactId);
      if (!mounted) return;
      setState(
        () => _items = _items
            .where((c) => c.contactId != contact.contactId)
            .toList(),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileRemoveFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Reloads the whole list on success rather than patching [_items] locally — setting a
  /// new primary also clears whichever contact was primary before, and re-fetching is the
  /// simplest way to reflect that server-side side effect correctly.
  Future<void> _setPrimary(EmergencyContact contact) async {
    if (_token == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _contacts.setPrimary(_token!, contact.contactId);
      if (!mounted) return;
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.profileUpdateFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openAddSheet() async {
    if (_token == null) return;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContactSheet(token: _token!, repository: _contacts),
    );
    if (saved == true) _load();
  }

  Future<void> _openEditSheet(EmergencyContact contact) async {
    if (_token == null) return;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContactSheet(
        token: _token!,
        repository: _contacts,
        existing: contact,
      ),
    );
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.profileEmergencyContacts)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        label: Text(l10n.profileAddContact),
        icon: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: _loading
            ? const PavioSkeletonList()
            : _error != null
            ? _ErrorState(message: _error!(l10n), onRetry: _load)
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
                      child: _items.isEmpty
                          ? ListView(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(
                                    PavioSpacing.s24,
                                  ),
                                  child: Text(
                                    l10n.profileNoEmergencyContacts,
                                    style: PavioText.body.copyWith(
                                      color: PavioColors.ink500,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(PavioSpacing.s24),
                              itemCount: _items.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: PavioSpacing.s12),
                              itemBuilder: (context, index) {
                                final item = _items[index];
                                return InkWell(
                                  // Also off while busy: a tap on a button that
                                  // is off would otherwise open the card.
                                  onTap: _busy
                                      ? null
                                      : () => _openEditSheet(item),
                                  borderRadius: BorderRadius.circular(
                                    PavioRadius.card,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(
                                      PavioSpacing.s16,
                                    ),
                                    decoration: BoxDecoration(
                                      color: PavioColors.white,
                                      border: Border.all(
                                        color: PavioColors.line,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        PavioRadius.card,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      item.name,
                                                      style: PavioText.h3,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  if (item.isPrimary) ...[
                                                    const SizedBox(
                                                      width: PavioSpacing.s8,
                                                    ),
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 10,
                                                            vertical: 4,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: PavioColors
                                                            .primary50,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              PavioRadius.pill,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        l10n.profilePrimary,
                                                        style: PavioText.badge
                                                            .copyWith(
                                                              color: PavioColors
                                                                  .primary700,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              const SizedBox(
                                                height: PavioSpacing.s4,
                                              ),
                                              Text(
                                                [
                                                  item.phone,
                                                  if (item.relationship != null)
                                                    item.relationship!,
                                                ].join(' · '),
                                                style: PavioText.bodySmall
                                                    .copyWith(
                                                      color:
                                                          PavioColors.ink500,
                                                    ),
                                              ),
                                              if (!item.isPrimary) ...[
                                                const SizedBox(
                                                  height: PavioSpacing.s8,
                                                ),
                                                Align(
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: TextButton(
                                                    style: TextButton.styleFrom(
                                                      padding: EdgeInsets.zero,
                                                      minimumSize: const Size(
                                                        0,
                                                        0,
                                                      ),
                                                      tapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                    ),
                                                    onPressed: _busy
                                                        ? null
                                                        : () => _setPrimary(
                                                            item,
                                                          ),
                                                    child: Text(
                                                      l10n.profileSetPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            Icons.delete_outline,
                                            color: PavioColors.negativeFg,
                                          ),
                                          tooltip: l10n.profileDelete,
                                          onPressed: _busy
                                              ? null
                                              : () => _delete(item),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _ContactSheet extends StatefulWidget {
  const _ContactSheet({
    required this.token,
    required this.repository,
    this.existing,
  });

  final String token;
  final EmergencyContactsRepository repository;
  final EmergencyContact? existing;

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
  late final _nameController = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final _phoneController = TextEditingController(
    text: widget.existing?.phone ?? '',
  );
  late final _relationshipController = TextEditingController(
    text: widget.existing?.relationship ?? '',
  );
  bool _submitting = false;
  String Function(AppLocalizations l10n)? _error;

  bool get _isEditing => widget.existing != null;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _relationshipController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      setState(() => _error = (l10n) => l10n.profileNamePhoneRequired);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final relationship = _relationshipController.text.trim().isEmpty
        ? null
        : _relationshipController.text.trim();
    try {
      if (_isEditing) {
        await widget.repository.update(
          widget.token,
          widget.existing!.contactId,
          name: name,
          phone: phone,
          relationship: relationship,
        );
      } else {
        await widget.repository.add(
          widget.token,
          name: name,
          phone: phone,
          relationship: relationship,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      setState(() => _error = (_) => e.message);
    } catch (_) {
      setState(() => _error = (l10n) => l10n.profileContactSaveFailed);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        decoration: const BoxDecoration(
          color: PavioColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(PavioRadius.bottomSheetTop),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: PavioSpacing.s16),
                color: PavioColors.line,
              ),
            ),
            Text(
              _isEditing ? l10n.profileEditContact : l10n.profileAddContact,
              style: PavioText.h2,
            ),
            const SizedBox(height: PavioSpacing.s16),
            Text(l10n.profileName, style: PavioText.label),
            const SizedBox(height: PavioSpacing.s8),
            TextField(controller: _nameController, style: PavioText.body),
            const SizedBox(height: PavioSpacing.s16),
            Text(l10n.profilePhone, style: PavioText.label),
            const SizedBox(height: PavioSpacing.s8),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: PavioText.body,
            ),
            const SizedBox(height: PavioSpacing.s16),
            Text(l10n.profileRelationship, style: PavioText.label),
            const SizedBox(height: PavioSpacing.s8),
            TextField(
              controller: _relationshipController,
              style: PavioText.body,
              decoration: InputDecoration(
                hint: PavioHint(l10n.profileRelationshipHint),
                errorText: _error?.call(l10n),
              ),
            ),
            const SizedBox(height: PavioSpacing.s24),
            PavioPrimaryButton(
              label: _isEditing ? l10n.commonSave : l10n.profileAdd,
              loading: _submitting,
              loadingLabel: _isEditing ? l10n.profileSaving : l10n.profileAdding,
              onPressed: _submit,
            ),
            const SizedBox(height: PavioSpacing.s8),
          ],
        ),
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
