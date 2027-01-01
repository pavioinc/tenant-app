import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/pavio_colors.dart';
import '../theme/pavio_spacing.dart';
import '../theme/pavio_text_styles.dart';

/// Lets a person pick the language. Each is written in its own script, and one nobody who reads it
/// has checked yet is marked "draft" in its own words.
Future<void> showLanguagePicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: PavioColors.white,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PavioSpacing.s16,
              ),
              child: Text(sheetContext.l10n.languageLabel, style: PavioText.h3),
            ),
            const SizedBox(height: PavioSpacing.s8),
            for (final language in appLanguages)
              ListTile(
                title: Text(language.label, style: PavioText.body),
                selected: language.code == AppLanguage.instance.option.code,
                trailing: language.code == AppLanguage.instance.option.code
                    ? const Icon(Icons.check, color: PavioColors.primary700)
                    : null,
                onTap: () {
                  AppLanguage.instance.choose(language.locale);
                  Navigator.of(sheetContext).pop();
                },
              ),
            const SizedBox(height: PavioSpacing.s8),
          ],
        ),
      ),
    ),
  );
}

/// The small "language" control for screens seen before signing in.
class PavioLanguageButton extends StatelessWidget {
  const PavioLanguageButton({super.key, this.color});

  /// For a dark header.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLanguage.instance,
      builder: (context, _, _) => TextButton.icon(
        onPressed: () => showLanguagePicker(context),
        style: color == null
            ? null
            : TextButton.styleFrom(foregroundColor: color),
        icon: const Icon(Icons.language, size: PavioSpacing.s16),
        label: Text(
          AppLanguage.instance.option.name,
          semanticsLabel:
              '${context.l10n.languageLabel}: ${AppLanguage.instance.option.name}',
        ),
      ),
    );
  }
}
