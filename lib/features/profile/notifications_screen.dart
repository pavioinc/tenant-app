import 'package:material_ui/material_ui.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_fit.dart';

/// UserScreen's "Notifications" row. Deliberately read-only — notification-service only
/// has a device-token register/unregister API (see push_notifications.dart); there is no
/// per-category preferences endpoint to back real toggles yet (confirmed 2026-08-27), and
/// this app doesn't ship fake switches that don't persist anywhere. Once a preferences API
/// exists, this becomes the natural place to wire it up.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.profileNotifications)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PavioSpacing.s24),
          children: [
            Text(
              l10n.profileNotificationsIntro,
              style: PavioText.body.copyWith(color: PavioColors.ink500),
            ),
            const SizedBox(height: PavioSpacing.s24),
            _ChannelCard(
              icon: Icons.notifications_active_outlined,
              title: l10n.profilePushTitle,
              description: l10n.profilePushBody,
            ),
            const SizedBox(height: PavioSpacing.s12),
            _ChannelCard(
              icon: Icons.chat_outlined,
              title: l10n.profileMessagesTitle,
              description: l10n.profileMessagesBody,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({required this.icon, required this.title, required this.description});

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PavioSpacing.s16),
      decoration: BoxDecoration(color: PavioColors.white, border: Border.all(color: PavioColors.line), borderRadius: BorderRadius.circular(PavioRadius.card)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PavioColors.primary700),
          const SizedBox(width: PavioSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PavioText.body.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: PavioSpacing.s4),
                Text(description, style: PavioText.bodySmall.copyWith(color: PavioColors.ink500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
