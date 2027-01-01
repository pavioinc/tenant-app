import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/cache_store.dart';
import '../../core/cached_fetch.dart';
import '../../core/date_utils.dart';
import '../../core/file_picker_service.dart';
import '../../core/share_service.dart';
import '../../core/url_opener.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_skeleton.dart';
import '../../widgets/pavio_stale_banner.dart';
import '../auth/auth_repository.dart';
import 'documents_repository.dart';
import '../../widgets/pavio_fit.dart';

const _fileTypeLabels = {
  'application/pdf': 'PDF',
  'image/jpeg': 'JPG',
  'image/png': 'PNG',
};

String _fileTypeLabel(String contentType) =>
    _fileTypeLabels[contentType] ?? contentType.split('/').last.toUpperCase();

/// "245760" → "240 KB" — binary (1024-based) units, matching how a phone's own file
/// picker/gallery already shows sizes to this renter, not SI (1000-based) ones.
String _fileSizeLabel(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

({Color bg, Color fg, IconData icon}) _fileVisual(TenantDocument document) {
  if (document.status == 'verified') {
    return (
      bg: PavioColors.positiveTint,
      fg: PavioColors.positiveTextOnTint,
      icon: Icons.verified,
    );
  }
  if (document.contentType == 'application/pdf') {
    return (
      bg: PavioColors.negativeTint,
      fg: PavioColors.negativeTextOnTint,
      icon: Icons.picture_as_pdf,
    );
  }
  return (
    bg: PavioColors.infoTint,
    fg: PavioColors.infoTextOnTint,
    icon: Icons.image,
  );
}

/// Redesigned (doc option "1f") from two adjacent 48px icon buttons — irreversible
/// delete 8px from download, no way to tell two Aadhaar scans apart (design review
/// finding TT-2) — into: one overflow menu per row (Download/Share/Delete…, delete
/// still behind the existing confirm dialog), and a type · size · date subtitle so two
/// scans of the same document actually read as different files. Size/date were nowhere
/// in the schema before migration 039; status (manager-reviewed or not) already was —
/// a verified document gets the same green "verified" treatment CLO-232's Documents
/// redesign gave it on the owner-dashboard side, and a rejected one surfaces the
/// manager's own note instead of leaving a renter to guess why nothing happened.
class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({
    super.key,
    this.authRepository,
    this.documentsRepository,
    this.cacheStore,
    this.filePicker,
    this.urlOpener,
    this.shareService,
  });

  final AuthRepository? authRepository;
  final DocumentsRepository? documentsRepository;
  final CacheStore? cacheStore;
  final FilePickerService? filePicker;
  final UrlOpener? urlOpener;
  final ShareService? shareService;

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final DocumentsRepository _documents =
      widget.documentsRepository ?? DocumentsRepository();
  late final CacheStore _cache =
      widget.cacheStore ?? const SharedPreferencesCacheStore();
  late final FilePickerService _filePicker =
      widget.filePicker ?? const RealFilePickerService();
  late final UrlOpener _urlOpener = widget.urlOpener ?? const RealUrlOpener();
  late final ShareService _shareService =
      widget.shareService ?? const RealShareService();

  String? _token;
  String? _residentId;
  List<TenantDocument> _items = [];
  bool _loading = true;
  /// The file picker is open.
  bool _picking = false;
  bool _uploading = false;

  /// A row's action (download, share or delete) is on its way.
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
      final result = await fetchWithCache<List<TenantDocument>>(
        cache: _cache,
        residentId: _residentId!,
        cacheKey: 'documents',
        fetchNetwork: () => _documents.list(_token!),
        toJson: (items) => items.map((d) => d.toJson()).toList(),
        fromJson: (json) => (json as List)
            .map((d) => TenantDocument.fromJson(d as Map<String, dynamic>))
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
      setState(() => _error = (l10n) => l10n.documentsLoadFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _upload() async {
    if (_token == null || _picking || _uploading) return;
    setState(() => _picking = true);
    try {
      final picked = await _filePicker.pickDocument();
      if (picked == null || !mounted) return;
      setState(() => _uploading = true);
      await _documents.upload(
        _token!,
        label: picked.name,
        contentType: picked.contentType,
        bytes: picked.bytes,
      );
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
        SnackBar(content: Text(context.l10n.documentsUploadFailed)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _picking = false;
          _uploading = false;
        });
      }
    }
  }

  Future<void> _download(TenantDocument document) async {
    if (_token == null || _busy) return;
    setState(() => _busy = true);
    try {
      final url = await _documents.downloadUrl(_token!, document.documentId);
      await _urlOpener.open(url);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.documentsOpenFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share(TenantDocument document) async {
    if (_token == null || _busy) return;
    setState(() => _busy = true);
    try {
      final url = await _documents.downloadUrl(_token!, document.documentId);
      await _shareService.shareUrl(url);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.documentsShareFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(TenantDocument document) async {
    if (_token == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _confirmAndDelete(document);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmAndDelete(TenantDocument document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(context.l10n.documentsRemoveTitle),
        content: Text(context.l10n.documentsRemoveBody(document.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.documentsRemove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _documents.delete(_token!, document.documentId);
      if (!mounted) return;
      setState(
        () => _items = _items
            .where((d) => d.documentId != document.documentId)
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
    }
  }

  void _onMenuSelected(String action, TenantDocument document) {
    switch (action) {
      case 'download':
        _download(document);
      case 'share':
        _share(document);
      case 'delete':
        _delete(document);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.documentsTitle)),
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
                                    l10n.documentsEmpty,
                                    style: PavioText.body.copyWith(
                                      color: PavioColors.ink500,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView(
                              padding: const EdgeInsets.all(PavioSpacing.s24),
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: PavioColors.white,
                                    border: Border.all(
                                      color: PavioColors.line,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      PavioRadius.card,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < _items.length;
                                        i++
                                      ) ...[
                                        _DocumentRow(
                                          document: _items[i],
                                          enabled: !_busy,
                                          onMenuSelected: (action) =>
                                              _onMenuSelected(
                                                action,
                                                _items[i],
                                              ),
                                        ),
                                        if (i != _items.length - 1)
                                          const Divider(
                                            height: 1,
                                            indent: 70,
                                            color: PavioColors.line,
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: PavioSpacing.s16),
                                Text(
                                  l10n.documentsVisibility,
                                  style: PavioText.bodySmall.copyWith(
                                    color: PavioColors.ink500,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  _UploadBar(
                    uploading: _uploading,
                    onPressed: _picking || _uploading ? null : _upload,
                  ),
                ],
              ),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.document,
    required this.enabled,
    required this.onMenuSelected,
  });

  final TenantDocument document;
  final bool enabled;
  final ValueChanged<String> onMenuSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visual = _fileVisual(document);
    final sizeLabel = document.fileSizeBytes != null
        ? _fileSizeLabel(document.fileSizeBytes!)
        : null;
    final subtitleParts = [
      _fileTypeLabel(document.contentType),
      ?sizeLabel,
      formatDisplayDate(document.uploadedAt),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: visual.bg,
              borderRadius: BorderRadius.circular(PavioRadius.md),
            ),
            child: Icon(visual.icon, size: 21, color: visual.fg),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  document.label,
                  style: PavioText.body.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(subtitleParts.join(' · '), style: PavioText.caption),
                if (document.status == 'rejected') ...[
                  const SizedBox(height: 3),
                  Text(
                    document.reviewNote != null
                        ? l10n.documentsRejectedWithNote(document.reviewNote!)
                        : l10n.documentsRejected,
                    style: PavioText.caption.copyWith(
                      color: PavioColors.negativeFg,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            enabled: enabled,
            icon: const Icon(Icons.more_vert, color: PavioColors.ink500),
            color: PavioColors.ink900,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PavioRadius.lg),
            ),
            onSelected: onMenuSelected,
            itemBuilder: (context) => [
              _menuItem(
                'download',
                Icons.download_outlined,
                l10n.documentsDownload,
              ),
              _menuItem('share', Icons.ios_share, l10n.documentsShare),
              const PopupMenuDivider(height: 1),
              _menuItem(
                'delete',
                Icons.delete_outline,
                l10n.documentsDelete,
                color: PavioColors.negativeTintBorder,
              ),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label, {
    Color color = PavioColors.white,
  }) {
    return PopupMenuItem<String>(
      value: value,
      height: 46,
      child: Row(
        children: [
          Icon(icon, size: 19, color: color),
          const SizedBox(width: PavioSpacing.s12),
          Text(
            label,
            style: PavioText.body.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _UploadBar extends StatelessWidget {
  const _UploadBar({required this.uploading, required this.onPressed});

  final bool uploading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        PavioSpacing.s24,
        PavioSpacing.s12,
        PavioSpacing.s24,
        PavioSpacing.s24,
      ),
      decoration: const BoxDecoration(
        color: PavioColors.white,
        border: Border(top: BorderSide(color: PavioColors.line)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: uploading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(PavioColors.white),
                  ),
                )
              : const Icon(Icons.upload_outlined, size: 20),
          label: Text(
            uploading
                ? context.l10n.documentsUploading
                : context.l10n.documentsUpload,
          ),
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
