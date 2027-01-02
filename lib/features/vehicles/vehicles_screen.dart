import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/cache_store.dart';
import '../../core/cached_fetch.dart';
import '../../core/date_utils.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_skeleton.dart';
import '../../widgets/pavio_stale_banner.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'vehicles_repository.dart';
import '../../widgets/pavio_fit.dart';

const _vehicleTypeIcons = {
  'bike': Icons.two_wheeler,
  'car': Icons.directions_car,
};

IconData _vehicleIcon(String type) => _vehicleTypeIcons[type] ?? Icons.commute;

/// Redesigned (doc option "1h") — plates move from `h3` proportional text into
/// `PavioText.mono` (the "scanned digit-by-digit" case its own doc comment names,
/// never actually used here before this pass), each row gets a type icon and an
/// overflow menu instead of a bare red delete icon, and — since this list is
/// realistically one or two rows — "Add a vehicle" becomes an inline dashed row in the
/// content flow rather than a FAB floating over content that short.
class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({
    super.key,
    this.authRepository,
    this.vehiclesRepository,
    this.cacheStore,
  });

  final AuthRepository? authRepository;
  final VehiclesRepository? vehiclesRepository;
  final CacheStore? cacheStore;

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final VehiclesRepository _vehicles =
      widget.vehiclesRepository ?? VehiclesRepository();
  late final CacheStore _cache =
      widget.cacheStore ?? const SharedPreferencesCacheStore();

  String? _token;
  String? _residentId;
  List<Vehicle> _items = [];

  /// Null until it has loaded, and when it could not be: the vehicles show without it.
  Parking? _parking;
  bool _parkingFailed = false;
  bool _parkingBusy = false;
  bool _deleting = false;

  /// Kept until the request goes through, so that trying again cannot make two.
  final _requestKeys = <String, String>{};
  bool _loading = true;
  bool _stale = false;
  DateTime? _lastSyncedAt;

  /// Put into words when drawn, so that it follows the language.
  String Function(AppLocalizations)? _error;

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
      final result = await fetchWithCache<List<Vehicle>>(
        cache: _cache,
        residentId: _residentId!,
        cacheKey: 'vehicles',
        fetchNetwork: () => _vehicles.list(_token!),
        toJson: (items) => items.map((v) => v.toJson()).toList(),
        fromJson: (json) => (json as List)
            .map((v) => Vehicle.fromJson(v as Map<String, dynamic>))
            .toList(),
      );
      if (!mounted) return;
      setState(() {
        _items = result.data;
        _stale = result.stale;
        _lastSyncedAt = result.lastSyncedAt;
      });
      if (!result.stale) unawaited(_loadParking());
    } on ApiException catch (e) {
      setState(() => _error = (_) => e.message);
    } catch (_) {
      setState(() => _error = (l10n) => l10n.vehiclesLoadFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Not cached: what is shown offers actions, which need the server anyway.
  Future<void> _loadParking() async {
    try {
      final parking = await _vehicles.parking(_token!);
      if (!mounted) return;
      setState(() {
        _parking = parking;
        _parkingFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _parking = null;
        _parkingFailed = true;
      });
    }
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String action,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ==
      true;

  void _say(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  /// Marks parking busy from the question to the answer, so that a second tap
  /// cannot ask twice.
  Future<void> _whileParkingBusy(Future<void> Function() action) async {
    if (_parkingBusy) return;
    setState(() => _parkingBusy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _parkingBusy = false);
    }
  }

  Future<void> _changeParking(Future<Parking> Function() change) async {
    try {
      final parking = await change();
      if (!mounted) return;
      setState(() => _parking = parking);
    } on ApiException catch (e) {
      if (!mounted) return;
      _say(e.message);
      // What was on screen is out of date: a space was taken, or a request answered.
      await _loadParking();
    } catch (_) {
      if (!mounted) return;
      _say(context.l10n.vehiclesSendFailed);
    }
  }

  Future<void> _requestParking(Vehicle vehicle, VehicleParking parking) =>
      _whileParkingBusy(() => _confirmAndRequestParking(vehicle, parking));

  Future<void> _confirmAndRequestParking(
    Vehicle vehicle,
    VehicleParking parking,
  ) async {
    final l10n = context.l10n;
    final sure = await _confirm(
      title: l10n.vehiclesRequestTitle,
      body: parking.price > 0
          ? l10n.vehiclesRequestBodyPaid(formatPaise(parking.price))
          : l10n.vehiclesRequestBodyFree,
      action: l10n.vehiclesSendRequest,
    );
    if (!sure || !mounted) return;
    final key = _requestKeys.putIfAbsent(
      vehicle.vehicleId,
      () =>
          'parking-${vehicle.vehicleId}-${DateTime.now().microsecondsSinceEpoch}',
    );
    await _changeParking(() async {
      final updated = await _vehicles.requestParking(
        _token!,
        vehicleId: vehicle.vehicleId,
        idempotencyKey: key,
      );
      _requestKeys.remove(vehicle.vehicleId);
      return updated;
    });
  }

  Future<void> _stopParking(Vehicle vehicle, VehicleParking parking) =>
      _whileParkingBusy(() => _confirmAndStopParking(vehicle, parking));

  Future<void> _confirmAndStopParking(
    Vehicle vehicle,
    VehicleParking parking,
  ) async {
    final requested = parking.state == 'requested';
    final lastDay = parking.stopLastDay;
    final notStarted =
        lastDay != null &&
        parking.startsOn != null &&
        lastDay.compareTo(parking.startsOn!) < 0;
    final l10n = context.l10n;
    final sure = await _confirm(
      title: requested ? l10n.vehiclesWithdrawTitle : l10n.vehiclesStopTitle,
      body: requested
          ? l10n.vehiclesWithdrawBody(vehicle.plateNumber)
          : notStarted
          ? l10n.vehiclesStopNotStarted
          : l10n.vehiclesStopBody(formatDisplayDate(lastDay ?? '')),
      action: requested ? l10n.vehiclesWithdraw : l10n.vehiclesStopParking,
    );
    if (!sure || !mounted) return;
    await _changeParking(() => _vehicles.stopParking(_token!, parking.passId!));
  }

  Future<void> _delete(Vehicle vehicle) async {
    if (_token == null || _deleting) return;
    if (_parking?.byVehicle[vehicle.vehicleId]?.state == 'requested') {
      _say(context.l10n.vehiclesWithdrawFirst);
      return;
    }
    setState(() => _deleting = true);
    try {
      await _confirmAndDelete(vehicle);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  Future<void> _confirmAndDelete(Vehicle vehicle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(context.l10n.vehiclesRemoveTitle),
        content: Text(context.l10n.vehiclesRemoveBody(vehicle.plateNumber)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.vehiclesRemove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _vehicles.delete(_token!, vehicle.vehicleId);
      if (!mounted) return;
      setState(
        () => _items = _items
            .where((v) => v.vehicleId != vehicle.vehicleId)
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
        SnackBar(content: Text(context.l10n.vehiclesRemoveFailed)),
      );
    }
  }

  Future<void> _openAddSheet() async {
    if (_token == null) return;
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _AddVehicleSheet(token: _token!, vehiclesRepository: _vehicles),
    );
    if (added == true) _load();
  }

  /// Why parking cannot be asked for, where there is parking to ask for.
  String? get _parkingNote {
    final parking = _parking;
    if (parking == null || parking.canRequest || parking.full.isEmpty) {
      return null;
    }
    return parking.message;
  }

  Widget _row(Vehicle vehicle) {
    final parking = _parking?.byVehicle[vehicle.vehicleId];
    final full = _parking?.full[vehicle.vehicleType];
    final mayAsk =
        parking != null &&
        _parking!.canRequest &&
        full != null &&
        (parking.state == 'none' || parking.state == 'declined');
    return _VehicleRow(
      vehicle: vehicle,
      parking: parking,
      noSpace: mayAsk && full,
      canRequest: mayAsk && !full,
      onRequest: mayAsk && !full && !_parkingBusy
          ? () => _requestParking(vehicle, parking)
          : null,
      onStop:
          parking != null &&
              !_parkingBusy &&
              parking.passId != null &&
              (parking.state == 'requested' || parking.stopLastDay != null)
          ? () => _stopParking(vehicle, parking)
          : null,
      onDelete: _deleting ? null : () => _delete(vehicle),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.vehiclesTitle)),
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
                      child: ListView(
                        padding: const EdgeInsets.all(PavioSpacing.s24),
                        children: [
                          if (_items.isEmpty)
                            Text(
                              l10n.vehiclesEmpty,
                              style: PavioText.body.copyWith(
                                color: PavioColors.ink500,
                              ),
                            )
                          else ...[
                            if (_parkingFailed || _parkingNote != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: PavioSpacing.s12,
                                ),
                                child: Text(
                                  _parkingFailed
                                      ? l10n.vehiclesParkingLoadFailed
                                      : _parkingNote!,
                                  style: PavioText.caption,
                                ),
                              ),
                            Container(
                              decoration: BoxDecoration(
                                color: PavioColors.white,
                                border: Border.all(color: PavioColors.line),
                                borderRadius: BorderRadius.circular(
                                  PavioRadius.card,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  for (var i = 0; i < _items.length; i++) ...[
                                    _row(_items[i]),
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
                          ],
                          _AddVehicleDashedRow(onTap: _openAddSheet),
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

/// What a vehicle's parking reads as under its plate, or null when there is nothing to say.
String? _parkingLine(VehicleParking? parking, AppLocalizations l10n) {
  if (parking == null) return null;
  final price = parking.price > 0
      ? l10n.vehiclesPriceMonthly(formatPaise(parking.price))
      : l10n.vehiclesPriceFree;
  final space = parking.spaceLabel == null
      ? null
      : l10n.vehiclesSpace(parking.spaceLabel!);
  return switch (parking.state) {
    'active' => [l10n.vehiclesParking, ?space, price].join(' · '),
    'scheduled' => [
      l10n.vehiclesParkingFrom(formatDisplayDate(parking.startsOn ?? '')),
      ?space,
      price,
    ].join(' · '),
    'ending' => [
      l10n.vehiclesParkingUntil(formatDisplayDate(parking.endsOn ?? '')),
      ?space,
    ].join(' · '),
    'requested' => l10n.vehiclesParkingRequested,
    'declined' => l10n.vehiclesParkingDeclined(parking.rejectReason ?? ''),
    _ => null,
  };
}

class _VehicleRow extends StatelessWidget {
  const _VehicleRow({
    required this.vehicle,
    required this.onDelete,
    this.parking,
    this.noSpace = false,
    this.canRequest = false,
    this.onRequest,
    this.onStop,
  });

  final Vehicle vehicle;
  final VehicleParking? parking;
  final bool noSpace;
  final bool canRequest;
  final VoidCallback? onRequest;
  final VoidCallback? onStop;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: PavioColors.primary50,
              borderRadius: BorderRadius.circular(PavioRadius.md),
            ),
            child: Icon(
              _vehicleIcon(vehicle.vehicleType),
              size: 21,
              color: PavioColors.primary700,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  vehicle.plateNumber,
                  style: PavioText.mono.copyWith(
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    vehicleTypeLabel(l10n, vehicle.vehicleType),
                    if (vehicle.color != null) vehicle.color!,
                  ].join(' · '),
                  style: PavioText.caption,
                ),
                if (_parkingLine(parking, l10n) case final line?) ...[
                  const SizedBox(height: 3),
                  Text(
                    line,
                    style: PavioText.caption.copyWith(
                      color: PavioColors.primary700,
                    ),
                  ),
                ],
                if (noSpace) ...[
                  const SizedBox(height: 3),
                  Text(l10n.vehiclesNoSpace, style: PavioText.caption),
                ],
                if (canRequest)
                  TextButton(
                    onPressed: onRequest,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),
                    child: Text(
                      parking!.price > 0
                          ? l10n.vehiclesRequestParkingPaid(
                              formatPaise(parking!.price),
                            )
                          : l10n.vehiclesRequestParkingFree,
                    ),
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: PavioColors.ink500),
            color: PavioColors.ink900,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PavioRadius.lg),
            ),
            onSelected: (value) =>
                value == 'stop' ? onStop?.call() : onDelete?.call(),
            itemBuilder: (context) => [
              if (onStop != null)
                PopupMenuItem<String>(
                  value: 'stop',
                  height: 46,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_parking,
                        size: 19,
                        color: PavioColors.white,
                      ),
                      const SizedBox(width: PavioSpacing.s12),
                      Flexible(
                        child: Text(
                          parking?.state == 'requested'
                              ? l10n.vehiclesMenuWithdraw
                              : l10n.vehiclesMenuStop,
                          style: PavioText.body.copyWith(
                            color: PavioColors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              PopupMenuItem<String>(
                value: 'delete',
                enabled: onDelete != null,
                height: 46,
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_outline,
                      size: 19,
                      color: PavioColors.negativeTintBorder,
                    ),
                    const SizedBox(width: PavioSpacing.s12),
                    Flexible(
                      child: Text(
                        l10n.vehiclesMenuDelete,
                        style: PavioText.body.copyWith(
                          color: PavioColors.negativeTintBorder,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hand-rolled rather than a `dotted_border` dependency — one dashed rounded-rect
/// stroke is little enough code to not be worth a new package for it. Stroke width,
/// radius, and dash pattern are fixed to this one call site's needs rather than
/// exposed as parameters nothing here varies.
class _DashedRRectBorderPainter extends CustomPainter {
  const _DashedRRectBorderPainter({required this.color});

  final Color color;

  static const _strokeWidth = 1.5;
  static const _dashWidth = 5.0;
  static const _gapWidth = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        _strokeWidth / 2,
        _strokeWidth / 2,
        size.width - _strokeWidth,
        size.height - _strokeWidth,
      ),
      const Radius.circular(PavioRadius.button),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + _dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + _gapWidth;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _AddVehicleDashedRow extends StatelessWidget {
  const _AddVehicleDashedRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedRRectBorderPainter(color: PavioColors.ink300),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PavioRadius.button),
          child: SizedBox(
            height: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, size: 19, color: PavioColors.primary700),
                const SizedBox(width: PavioSpacing.s8),
                Flexible(
                  child: Text(
                    context.l10n.vehiclesAddRow,
                    style: PavioText.body.copyWith(
                      color: PavioColors.primary700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddVehicleSheet extends StatefulWidget {
  const _AddVehicleSheet({
    required this.token,
    required this.vehiclesRepository,
  });

  final String token;
  final VehiclesRepository vehiclesRepository;

  @override
  State<_AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends State<_AddVehicleSheet> {
  String _vehicleType = vehicleTypes.first;
  final _plateController = TextEditingController();
  final _colorController = TextEditingController();
  bool _submitting = false;

  /// Put into words when drawn, so that it follows the language.
  String Function(AppLocalizations)? _error;

  @override
  void dispose() {
    _plateController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_plateController.text.trim().isEmpty) {
      setState(() => _error = (l10n) => l10n.vehiclesEnterPlate);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.vehiclesRepository.add(
        widget.token,
        plateNumber: _plateController.text.trim(),
        vehicleType: _vehicleType,
        color: _colorController.text.trim().isEmpty
            ? null
            : _colorController.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      setState(() => _error = (_) => e.message);
    } catch (_) {
      setState(() => _error = (l10n) => l10n.vehiclesAddFailed);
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
            Text(l10n.vehiclesAddTitle, style: PavioText.h2),
            const SizedBox(height: PavioSpacing.s16),
            Text(l10n.vehiclesPlateNumber, style: PavioText.label),
            const SizedBox(height: PavioSpacing.s8),
            TextField(
              controller: _plateController,
              style: PavioText.body,
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: PavioSpacing.s16),
            Text(l10n.vehiclesType, style: PavioText.label),
            const SizedBox(height: PavioSpacing.s8),
            DropdownButtonFormField<String>(
              initialValue: _vehicleType,
              items: [
                for (final t in vehicleTypes)
                  DropdownMenuItem(
                    value: t,
                    child: Text(vehicleTypeLabel(l10n, t)),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _vehicleType = value ?? _vehicleType),
            ),
            const SizedBox(height: PavioSpacing.s16),
            Text(l10n.vehiclesColorOptional, style: PavioText.label),
            const SizedBox(height: PavioSpacing.s8),
            TextField(
              controller: _colorController,
              style: PavioText.body,
              decoration: InputDecoration(errorText: _error?.call(l10n)),
            ),
            const SizedBox(height: PavioSpacing.s24),
            PavioPrimaryButton(
              label: l10n.vehiclesAdd,
              loading: _submitting,
              loadingLabel: l10n.vehiclesAdding,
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
              child: Text(context.l10n.homeTryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
