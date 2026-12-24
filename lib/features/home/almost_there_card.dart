import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_elevation.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';

typedef LockedArea = ({IconData icon, String label});

/// Redesigned locked state (2026-08-31, doc option "1n") — a fresh, unconnected account
/// has exactly one thing to do, so the screen shows exactly one card instead of the old
/// opacity-dimmed grid (which also failed contrast: 15px ink900 at 50% alpha on white is
/// ~2.3:1, below WCAG AA). The locked areas render as quiet chips, legible at full
/// opacity, instead of six disabled buttons each inviting its own SnackBar.
class AlmostThereCard extends StatelessWidget {
  const AlmostThereCard({
    super.key,
    required this.email,
    required this.checking,
    required this.onCheck,
    required this.locked,
  });

  final String? email;
  final bool checking;
  final VoidCallback onCheck;

  /// The areas that open once the resident is connected.
  final List<LockedArea> locked;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PavioSpacing.s20),
      decoration: BoxDecoration(
        color: PavioColors.white,
        border: Border.all(color: PavioColors.line),
        borderRadius: BorderRadius.circular(PavioRadius.card),
        boxShadow: PavioElevation.e1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: PavioColors.infoTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.link,
              size: 26,
              color: PavioColors.infoTextOnTint,
            ),
          ),
          const SizedBox(height: PavioSpacing.s16),
          Text('Almost there', style: PavioText.h3),
          const SizedBox(height: PavioSpacing.s8),
          Text.rich(
            TextSpan(
              style: PavioText.body,
              children: [
                const TextSpan(
                  text:
                      'Your account is ready. Ask your property manager to add ',
                ),
                if (email != null)
                  TextSpan(
                    text: email,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  )
                else
                  const TextSpan(
                    text: 'you using the email you signed up with',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                const TextSpan(
                  text:
                      " to your room — the moment they do, everything here unlocks on its own. There's no code to enter.",
                ),
              ],
            ),
          ),
          const SizedBox(height: PavioSpacing.s16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: checking ? null : onCheck,
              icon: checking
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh, size: 19),
              label: const Text('Check again'),
            ),
          ),
          if (email != null) ...[
            const SizedBox(height: PavioSpacing.s8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  await Clipboard.setData(ClipboardData(text: email!));
                  messenger?.showSnackBar(
                    const SnackBar(content: Text('Email address copied')),
                  );
                },
                child: Text(
                  'Copy my email address',
                  style: PavioText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: PavioColors.ink500,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: PavioSpacing.s20),
          Text(
            'Unlocks once you\'re connected',
            style: PavioText.label.copyWith(color: PavioColors.ink500),
          ),
          const SizedBox(height: PavioSpacing.s12),
          Wrap(
            spacing: PavioSpacing.s8,
            runSpacing: PavioSpacing.s8,
            children: [for (final area in locked) _LockedPill(area: area)],
          ),
        ],
      ),
    );
  }
}

class _LockedPill extends StatelessWidget {
  const _LockedPill({required this.area});

  final LockedArea area;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PavioSpacing.s12,
        vertical: PavioSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: PavioColors.offlineTint,
        borderRadius: BorderRadius.circular(PavioRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(area.icon, size: 15, color: PavioColors.offlineTextOnTint),
          const SizedBox(width: PavioSpacing.s4),
          Flexible(
            child: Text(
              area.label,
              style: PavioText.bodySmall.copyWith(
                color: PavioColors.offlineTextOnTint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
