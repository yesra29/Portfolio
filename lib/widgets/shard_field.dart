import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/loadout.dart';
import 'motion.dart';

/// Slow-drifting angular shards that lean away from the pointer.
class ShardField extends StatelessWidget {
  const ShardField({super.key, required this.pointer, required this.active});

  /// Pointer position, from -1 to 1 on each axis.
  final ValueNotifier<Offset> pointer;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = LoadoutScope.of(context);
    return RepaintBoundary(
      child: Loop(
        active: active,
        duration: const Duration(seconds: 26),
        builder: (context, t) => CustomPaint(
          size: Size.infinite,
          painter: _ShardPainter(t, pointer, colors),
        ),
      ),
    );
  }
}

class _Shard {
  _Shard(Random r)
      : x = r.nextDouble(),
        y = r.nextDouble(),
        size = 26 + r.nextDouble() * 92,
        phase = r.nextDouble() * 2 * pi,
        turn = r.nextDouble() * 2 * pi,
        depth = .3 + r.nextDouble() * .7,
        lean = .25 + r.nextDouble() * .5,
        color = r.nextInt(4);

  final double x, y, size, phase, turn, depth, lean;
  final int color;
}

final _shards = () {
  final random = Random(29);
  return List.generate(22, (_) => _Shard(random));
}();

class _ShardPainter extends CustomPainter {
  _ShardPainter(this.t, this.pointer, this.colors)
      : super(repaint: Listenable.merge([t, pointer]));

  final Animation<double> t;
  final ValueNotifier<Offset> pointer;
  final Loadout colors;

  @override
  void paint(Canvas canvas, Size size) {
    final palette = [colors.one, colors.two, colors.three, paper];
    final angle = t.value * 2 * pi;
    final count = size.width < 700 ? 12 : _shards.length;
    canvas.clipRect(Offset.zero & size);
    for (final s in _shards.take(count)) {
      final drift = Offset(sin(angle + s.phase), cos(angle + s.phase)) * 26;
      final push = -pointer.value * 34 * s.depth;
      canvas.save();
      canvas.translate(
        s.x * size.width + drift.dx * s.depth + push.dx,
        s.y * size.height + drift.dy * s.depth + push.dy,
      );
      canvas.rotate(s.turn + sin(angle + s.phase) * .35);
      final r = s.size;
      canvas.drawPath(
        Path()
          ..moveTo(-r * .5, -r * s.lean)
          ..lineTo(r * .5, -r * .5)
          ..lineTo(r * s.lean, r * .5)
          ..close(),
        Paint()..color = palette[s.color].withAlpha(210),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ShardPainter old) => old.colors != colors;
}
