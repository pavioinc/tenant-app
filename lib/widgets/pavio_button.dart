import 'package:material_ui/material_ui.dart';
import '../l10n/l10n.dart';
import '../theme/pavio_colors.dart';

/// Primary button with a loading state — "button keeps its width; label swaps or is
/// replaced by the spinner", per the design doc's Loading section. Wraps
/// ElevatedButtonTheme (see PavioTheme) rather than re-declaring size/radius/color.
class PavioPrimaryButton extends StatelessWidget {
  const PavioPrimaryButton({super.key, required this.label, required this.onPressed, this.loading = false, this.loadingLabel});

  final String label;
  final String? loadingLabel;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2.2, valueColor: AlwaysStoppedAnimation(PavioColors.white)),
                ),
                const SizedBox(width: 10),
                Flexible(child: Text(loadingLabel ?? context.l10n.profileButtonLoading)),
              ],
            )
          : Text(label, textAlign: TextAlign.center),
    );
  }
}
