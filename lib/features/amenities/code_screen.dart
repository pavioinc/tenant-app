import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import '../../core/api_client.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../auth/auth_repository.dart';
import 'amenities_repository.dart';
import '../../widgets/pavio_fit.dart';

/// How long a code is shown before a new one is fetched. A little short of the server's
/// two minutes, so that what is on screen always still works.
const _shown = Duration(seconds: 115);

/// The resident's code, to show at the desk: a QR to scan and six digits to read out.
class CodeScreen extends StatefulWidget {
  const CodeScreen({
    super.key,
    required this.auth,
    required this.repository,
    this.clock = DateTime.now,
    this.hint,
  });

  final AuthRepository auth;
  final AmenitiesRepository repository;
  final DateTime Function() clock;

  /// Where the resident shows it; the desk when not said.
  final String? hint;

  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  ResidentCode? _code;
  Object? _error;
  DateTime? _until;
  bool _fetching = false;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _fetch();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final until = _until;
      if (until != null && !widget.clock().isBefore(until)) _fetch();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _fetch() async {
    if (_fetching) return;
    _fetching = true;
    try {
      final session = await widget.auth.currentSession();
      if (session == null) throw StateError('no active session');
      final code = await widget.repository.issueCode(session.accessToken);
      if (mounted) {
        setState(() {
          _code = code;
          _until = widget.clock().add(_shown);
          _error = null;
        });
      }
    } catch (error) {
      // The old code is taken down: it may no longer work.
      if (mounted) {
        setState(() {
          _code = null;
          _until = null;
          _error = error;
        });
      }
    }
    _fetching = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = _error;
    final code = _code;
    final left = _until?.difference(widget.clock());
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.amenitiesMyCode)),
      backgroundColor: PavioColors.white,
      body: ListView(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        children: [
          Text(
            widget.hint ?? l10n.amenitiesCodeHint,
            style: PavioText.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: PavioSpacing.s24),
          if (code != null) ...[
            Center(
              child: SizedBox(
                width: 240,
                height: 240,
                child: Semantics(
                  label: l10n.amenitiesYourQrCode,
                  // Plain squares: the shape a camera reads most reliably.
                  child: PrettyQrView.data(
                    data: code.qrPayload,
                    decoration: const PrettyQrDecoration(
                      shape: PrettyQrSquaresSymbol(),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: PavioSpacing.s24),
            Semantics(
              label: l10n.amenitiesCodeSemantics(code.code.split('').join(' ')),
              excludeSemantics: true,
              child: Text(
                '${code.code.substring(0, 3)} ${code.code.substring(3)}',
                style: PavioText.display,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: PavioSpacing.s16),
            if (left != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(PavioRadius.pill),
                child: LinearProgressIndicator(
                  value: (left.inSeconds / _shown.inSeconds)
                      .clamp(0, 1)
                      .toDouble(),
                  minHeight: PavioSpacing.s4,
                  color: PavioColors.primary700,
                  backgroundColor: PavioColors.line,
                  semanticsLabel: l10n.amenitiesTimeUntilNewCode,
                ),
              ),
              const SizedBox(height: PavioSpacing.s8),
              Text(
                l10n.amenitiesNewCodeEveryTwoMinutes,
                style: PavioText.bodySmall.copyWith(color: PavioColors.ink500),
                textAlign: TextAlign.center,
              ),
            ],
          ] else if (failure != null) ...[
            Text(
              failure is ApiException
                  ? failure.message
                  : l10n.amenitiesCodeFailed,
              style: PavioText.body,
              textAlign: TextAlign.center,
            ),
            TextButton(onPressed: _fetch, child: Text(l10n.amenitiesTryAgain)),
          ] else
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
