import 'package:material_ui/material_ui.dart';
import '../../core/url_opener.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_fit.dart';

const supportEmail = 'support@pavio.tech';

/// UserScreen's "App Feedback" row. There's no feedback-submission API anywhere in the
/// backend (checked tenant-service, notification-service — the closest thing is the
/// Complaints feature, which is property-maintenance-specific, not general app feedback),
/// so this hands the tenant's message to their own email client via a mailto: link rather
/// than pretending to submit it somewhere.
class AppFeedbackScreen extends StatefulWidget {
  const AppFeedbackScreen({super.key, this.urlOpener});

  final UrlOpener? urlOpener;

  @override
  State<AppFeedbackScreen> createState() => _AppFeedbackScreenState();
}

class _AppFeedbackScreenState extends State<AppFeedbackScreen> {
  late final UrlOpener _urlOpener = widget.urlOpener ?? const RealUrlOpener();
  final _messageController = TextEditingController();
  String Function(AppLocalizations l10n)? _error;
  bool _sending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() => _error = (l10n) => l10n.profileWriteMessage);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final mailto = Uri(scheme: 'mailto', path: supportEmail, queryParameters: {'subject': 'Pavio app feedback', 'body': message});
    try {
      final opened = await _urlOpener.open(mailto.toString());
      if (!mounted) return;
      if (opened) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.profileOpeningEmail)));
        Navigator.of(context).pop();
      } else {
        setState(() => _error = (l10n) => l10n.contactsNoEmailApp(supportEmail));
      }
    } catch (_) {
      setState(() => _error = (l10n) => l10n.contactsNoEmailApp(supportEmail));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.profileAppFeedback)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PavioSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.profileFeedbackIntro, style: PavioText.body.copyWith(color: PavioColors.ink500)),
              const SizedBox(height: PavioSpacing.s24),
              Text(l10n.profileYourFeedback, style: PavioText.label),
              const SizedBox(height: PavioSpacing.s8),
              TextField(controller: _messageController, style: PavioText.body, minLines: 5, maxLines: 10),
              const SizedBox(height: PavioSpacing.s8),
              Text(l10n.profileFeedbackSentAs(supportEmail), style: PavioText.caption),
              if (_error != null) ...[
                const SizedBox(height: PavioSpacing.s16),
                Text(_error!(l10n), style: PavioText.body.copyWith(color: PavioColors.negativeFg)),
              ],
              const SizedBox(height: PavioSpacing.s24),
              PavioPrimaryButton(label: l10n.profileSend, loading: _sending, loadingLabel: l10n.authSending, onPressed: _send),
            ],
          ),
        ),
      ),
    );
  }
}
