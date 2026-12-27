import 'package:material_ui/material_ui.dart';

/// Corner shapes from the mockups.
abstract final class Shapes {
  static const leaf = BorderRadius.only(
    topLeft: Radius.circular(32),
    topRight: Radius.circular(10),
    bottomRight: Radius.circular(32),
    bottomLeft: Radius.circular(10),
  );
  static const leafReversed = BorderRadius.only(
    topLeft: Radius.circular(10),
    topRight: Radius.circular(32),
    bottomRight: Radius.circular(10),
    bottomLeft: Radius.circular(32),
  );
  static const clover = CloverBorder();
  static const burst = StarBorder(
    points: 10,
    innerRadiusRatio: 0.84,
    pointRounding: 0.5,
    valleyRounding: 0.4,
  );
}

/// Four-lobed clover, traced from the mockup's SVG path.
class CloverBorder extends OutlinedBorder {
  const CloverBorder({super.side});

  @override
  CloverBorder copyWith({BorderSide? side}) =>
      CloverBorder(side: side ?? this.side);

  @override
  ShapeBorder scale(double t) => CloverBorder(side: side.scale(t));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    const k = <double>[
      .8057, .9863, .6088, .86, .5, .86, //
      .3912, .86, .1943, .9863, .104, .896,
      .0137, .8057, .14, .6088, .14, .5,
      .14, .3912, .0137, .1943, .104, .104,
      .1943, .0137, .3912, .14, .5, .14,
      .6088, .14, .8057, .0137, .896, .104,
      .9863, .1943, .86, .3912, .86, .5,
      .86, .6088, .9863, .8057, .896, .896,
    ];
    double x(int i) => rect.left + k[i] * rect.width;
    double y(int i) => rect.top + k[i] * rect.height;
    final path = Path()
      ..moveTo(rect.left + .896 * rect.width, rect.top + .896 * rect.height);
    for (var i = 0; i < k.length; i += 6) {
      path.cubicTo(x(i), y(i + 1), x(i + 2), y(i + 3), x(i + 4), y(i + 5));
    }
    return path..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }
}

/// White in light mode; [dark] is the dark mode fill.
Color cardFill(BuildContext context, Color dark) =>
    Theme.of(context).brightness == Brightness.light
        ? Theme.of(context).colorScheme.surfaceContainerLowest
        : dark;

/// The hairline around light mode cards. Nothing in dark mode.
BorderSide cardSide(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
        ? BorderSide(
            color: Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: .55))
        : BorderSide.none;

RoundedRectangleBorder cardShape(
        BuildContext context, BorderRadiusGeometry radius) =>
    RoundedRectangleBorder(borderRadius: radius, side: cardSide(context));
