import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/pavio_text_styles.dart';

// The same words are longer in some languages. These keep them whole where there is no room to
// wrap, by drawing them a little smaller, but never smaller than [PavioShrink.floor] of the size
// the phone is set to. Where the words fit, nothing changes.

/// One line that is drawn a little smaller when it does not fit, and cut off with an ellipsis
/// when even that is not enough.
class PavioShrink extends StatelessWidget {
  const PavioShrink({super.key, this.alignment = Alignment.center, required this.child});

  /// How small text may be drawn, as a part of the size that was asked for.
  static const floor = 0.8;

  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    child: _Shrink(alignment: alignment.resolve(Directionality.of(context)), child: child),
  );
}

class _Shrink extends SingleChildRenderObjectWidget {
  const _Shrink({required this.alignment, required Widget super.child});

  final Alignment alignment;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderShrink(alignment);

  @override
  void updateRenderObject(BuildContext context, _RenderShrink renderObject) =>
      renderObject.alignment = alignment;
}

/// Like a FittedBox that only scales down, but no further than [PavioShrink.floor]. A FittedBox
/// has no such limit, and a widget built from the width on offer could not sit in a dialog.
class _RenderShrink extends RenderShiftedBox {
  _RenderShrink(this._alignment) : super(null);

  Alignment _alignment;
  set alignment(Alignment value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  double _scale = 1;

  /// Room for as much text as will fit once drawn at the smallest size.
  static BoxConstraints _forChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth / PavioShrink.floor);

  static double _scaleFor(BoxConstraints constraints, Size child) =>
      child.width > constraints.maxWidth ? constraints.maxWidth / child.width : 1;

  Offset _offsetFor(Size size, Size drawn) => _alignment.alongOffset(size - drawn as Offset);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final natural = child!.getDryLayout(_forChild(constraints));
    return constraints.constrain(natural * _scaleFor(constraints, natural));
  }

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline baseline) {
    final forChild = _forChild(constraints);
    final distance = child!.getDryBaseline(forChild, baseline);
    if (distance == null) return null;
    final natural = child!.getDryLayout(forChild);
    final scale = _scaleFor(constraints, natural);
    final drawn = natural * scale;
    return distance * scale + _offsetFor(constraints.constrain(drawn), drawn).dy;
  }

  @override
  void performLayout() {
    child!.layout(_forChild(constraints), parentUsesSize: true);
    _scale = _scaleFor(constraints, child!.size);
    final drawn = child!.size * _scale;
    size = constraints.constrain(drawn);
    (child!.parentData! as BoxParentData).offset = _offsetFor(size, drawn);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = child!.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance * _scale + (child!.parentData! as BoxParentData).offset.dy;
  }

  Matrix4 get _transform {
    final offset = (child!.parentData! as BoxParentData).offset;
    return Matrix4.translationValues(offset.dx, offset.dy, 0)
      ..multiply(Matrix4.diagonal3Values(_scale, _scale, 1));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(child!, offset),
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.multiply(_transform);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _transform,
        position: position,
        hitTest: (result, position) => child!.hitTest(result, position: position),
      );
}

/// A page title, which the app bar would otherwise cut off with an ellipsis.
class PavioAppBarTitle extends StatelessWidget {
  const PavioAppBarTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => PavioShrink(child: Text(text));
}

/// The hint of a single-line field, which the field would otherwise cut off.
class PavioHint extends StatelessWidget {
  const PavioHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => PavioShrink(
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      text,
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

/// [style] drawn at [ratio] of the size the phone would give it. The text that uses it must not
/// be scaled again ([TextScaler.noScaling]): large text is not scaled in proportion on every
/// phone, so a smaller font size alone could come out wider than was measured.
TextStyle shrunkStyle(BuildContext context, TextStyle style, double ratio) => style.copyWith(
  fontSize: MediaQuery.textScalerOf(context).scale(style.fontSize!) * ratio,
  letterSpacing: (style.letterSpacing ?? 0) * ratio,
);

/// Text that wraps between words but never inside one: a word wider than the line makes the
/// whole text smaller, down to [PavioShrink.floor]. Not for a parent that asks for intrinsic
/// sizes.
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
      if (needed <= constraints.maxWidth) return Text(text, textAlign: textAlign, style: style);
      // A pixel spare, so that rounding cannot push the last letter onto a new line.
      final ratio = math.max(PavioShrink.floor, (constraints.maxWidth - 1) / needed);
      return Text(
        text,
        textAlign: textAlign,
        textScaler: TextScaler.noScaling,
        style: shrunkStyle(context, drawn, ratio),
      );
    },
  );
}
