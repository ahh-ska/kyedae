import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Material 3 Expressive loader: a shape that morphs while it turns.
class Loader extends StatefulWidget {
  final double size;
  const Loader({super.key, this.size = 56});
  @override
  State<Loader> createState() => _LoaderState();
}

class _LoaderState extends State<Loader> with SingleTickerProviderStateMixin {
  static const _shapes = <ShapeBorder>[
    StarBorder(points: 10, innerRadiusRatio: .82, pointRounding: .5, valleyRounding: .4),
    StarBorder(points: 4, innerRadiusRatio: .65, pointRounding: .6, valleyRounding: .3),
    StarBorder.polygon(sides: 5, pointRounding: .5),
    CircleBorder(eccentricity: .6),
  ];
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2600))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Center(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final x = _c.value * _shapes.length;
          final i = x.floor() % _shapes.length;
          final t = Curves.easeInOutCubic.transform(x - x.floor());
          return Transform.rotate(
            angle: _c.value * 2 * math.pi,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: ShapeDecoration(
                color: color,
                shape: ShapeBorder.lerp(
                    _shapes[i], _shapes[(i + 1) % _shapes.length], t)!,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Wavy progress track: a line, or a ring when [ring] is true.
class Wavy extends StatelessWidget {
  final double value;
  final bool ring, thick;
  final Color? color, track;
  const Wavy(this.value,
      {super.key,
      this.ring = false,
      this.thick = false,
      this.color,
      this.track});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Semantics(
      value: '${(value * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 280),
        builder: (_, v, _) => CustomPaint(
          size: ring ? const Size(48, 48) : const Size(double.infinity, 16),
          painter: _WavePainter(v, ring, thick, color ?? c.primary,
              track ?? c.surfaceContainerHighest),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double v;
  final bool ring, thick;
  final Color on, off;
  _WavePainter(this.v, this.ring, this.thick, this.on, this.off);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ring ? 3.5 : 4.5
      ..strokeCap = StrokeCap.round
      ..color = on;
    final path = Path();
    if (ring) {
      for (var i = 0; i <= 180 * v; i++) {
        final a = i * math.pi / 90 - math.pi / 2;
        final r = s.width / 2 - 4 + 2 * math.sin(a * 10);
        final o = s.center(Offset.zero) + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      canvas.drawCircle(s.center(Offset.zero), s.width / 2 - 4, p..color = off);
      canvas.drawPath(path, p..color = on);
      return;
    }
    final y = s.height / 2, end = math.max(3.0, s.width * v);
    path.moveTo(3, y);
    for (var x = 3.0; x <= end; x++) {
      path.lineTo(x, y + 3.5 * math.sin((x - 3) * math.pi / 12));
    }
    canvas.drawPath(path, p);
    if (end + 10 < s.width) {
      canvas.drawLine(
          Offset(end + 10, y),
          Offset(s.width - 4, y),
          p
            ..color = off
            ..strokeWidth = thick ? 8 : 4.5);
      if (!thick) {
        canvas.drawCircle(Offset(s.width - 4, y), 3, Paint()..color = on);
      }
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.v != v || old.on != on || old.off != off;
}
