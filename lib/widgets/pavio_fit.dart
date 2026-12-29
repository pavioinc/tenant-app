import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import '../theme/pavio_text_styles.dart';

// The same words are longer in some languages. These keep them whole where there is no room to
// wrap, by drawing them a little smaller. Where the words fit, nothing changes.

/// A page title, which the app bar would otherwise cut off with an ellipsis.
class PavioAppBarTitle extends StatelessWidget {
  const PavioAppBarTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text));
}

/// The hint of a single-line field, which the field would otherwise cut off.
class PavioHint extends StatelessWidget {
  const PavioHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      text,
      maxLines: 1,
      // What the field would draw a hintText in.
      style: PavioText.body.merge(Theme.of(context).inputDecorationTheme.hintStyle),
    ),
  );
}

/// The width of the widest word of [text] drawn in [style], at the phone's text size.
double widestWordWidth(BuildContext context, String text, TextStyle style) {
  var widest = 0.0;
  for (final word in text.split(RegExp(r'\s+'))) {
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  return widest;
}

/// Text that wraps between words but never inside one: a word wider than the line makes the
/// whole text smaller. Not for a parent that asks for intrinsic sizes.
class PavioWholeWords extends StatelessWidget {
  const PavioWholeWords(this.text, {super.key, required this.style, this.textAlign});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final drawn = DefaultTextStyle.of(context).style.merge(style);
      final needed = widestWordWidth(context, text, drawn);
      // A pixel spare, so that rounding cannot push the last letter onto a new line.
      return Text(
        text,
        textAlign: textAlign,
        style: needed <= constraints.maxWidth
            ? style
            : style.copyWith(fontSize: drawn.fontSize! * (constraints.maxWidth - 1) / needed),
      );
    },
  );
}
