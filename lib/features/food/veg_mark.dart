import 'package:material_ui/material_ui.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';

/// The mark on food packets in India: a green dot for vegetarian, a brown triangle
/// otherwise. The shapes differ, so it does not rest on colour alone.
class VegMark extends StatelessWidget {
  const VegMark({super.key, required this.veg});

  final bool veg;

  @override
  Widget build(BuildContext context) {
    final colour = veg ? PavioColors.positiveFg : PavioColors.gold900;
    return Semantics(
      label: veg ? context.l10n.foodVegetarian : context.l10n.foodNonVegetarian,
      child: Container(
        width: PavioSpacing.s16,
        height: PavioSpacing.s16,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(color: colour, width: 1.5),
          borderRadius: BorderRadius.circular(PavioRadius.sm),
        ),
        child: CustomPaint(painter: _Shape(colour, round: veg)),
      ),
    );
  }
}

class _Shape extends CustomPainter {
  _Shape(this.colour, {required this.round});

  final Color colour;
  final bool round;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = colour;
    if (round) {
      canvas.drawCircle(size.center(Offset.zero), size.width / 2, paint);
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(size.width / 2, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Shape old) => old.colour != colour || old.round != round;
}
