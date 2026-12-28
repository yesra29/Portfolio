import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/loadout.dart';
import '../theme/type.dart';
import '../widgets/cut.dart';
import 'ability.dart';

const _stage = Size(460, 500);
const _card = Rect.fromLTWH(80, 36, 300, 428);

/// Yesra's contact card. It tilts with the pointer and is the stage that the
/// four abilities play on.
class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.pointer,
    required this.play,
    required this.ability,
  });

  final ValueNotifier<Offset> pointer;
  final Animation<double> play;
  final Ability? ability;

  @override
  Widget build(BuildContext context) {
    final colors = LoadoutScope.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox.fromSize(
        size: _stage,
        child: AnimatedBuilder(
          animation: Listenable.merge([pointer, play]),
          child: _CardFace(colors: colors),
          builder: (context, face) {
            final running = play.isAnimating;
            final hop = running && ability == Ability.publish
                ? sin(play.value * pi) * 26
                : 0.0;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0012)
                ..rotateX(-pointer.value.dy * .14)
                ..rotateY(pointer.value.dx * .20)
                ..rotateZ(-.035),
              child: CustomPaint(
                foregroundPainter: running && ability != null
                    ? _AbilityPainter(ability!, play.value, colors)
                    : null,
                child: Stack(
                  children: [
                    Positioned.fromRect(
                      rect: _card.translate(14, 16),
                      child: DecoratedBox(
                        decoration:
                            ShapeDecoration(color: ink, shape: cutShape(40)),
                      ),
                    ),
                    Positioned.fromRect(
                      rect: _card.translate(0, -hop),
                      child: face!,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({required this.colors});

  final Loadout colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(color: paper, shape: cutShape(40)),
      foregroundDecoration: ShapeDecoration(
        shape: cutShape(40, side: const BorderSide(color: ink, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 270,
            child: ColoredBox(
              color: colors.one,
              child: Image.asset(
                'assets/images/yesra.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                filterQuality: FilterQuality.medium,
                semanticLabel: 'Yesra Fatima smiling at the camera',
              ),
            ),
          ),
          Container(height: 3, color: ink),
          Expanded(
            child: Container(
              color: colors.two,
              padding: const EdgeInsets.fromLTRB(34, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Yesra Fatima', style: display(42)),
                  const SizedBox(height: 6),
                  Text('Flutter Developer', style: body(17, strong: true)),
                  Text('Bengaluru, India', style: body(16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AbilityPainter extends CustomPainter {
  _AbilityPainter(this.ability, this.t, this.colors);

  final Ability ability;
  final double t;
  final Loadout colors;

  List<Color> get _palette => [colors.one, colors.two, colors.three, paper];

  @override
  void paint(Canvas canvas, Size size) {
    switch (ability) {
      case Ability.redesign:
        _redesign(canvas);
      case Ability.scan:
        _scan(canvas);
      case Ability.addContacts:
        _import(canvas, size);
      case Ability.publish:
        _publish(canvas, size);
    }
  }

  /// Colour bands slash across the card.
  void _redesign(Canvas canvas) {
    canvas.save();
    canvas.clipPath(cutShape(40).getOuterPath(_card));
    const band = 90.0;
    final span = _card.width + _card.height + band * 4;
    final front = _card.left + span * Curves.easeInOut.transform(t);
    for (var i = 0; i < 4; i++) {
      final right = front - i * band;
      canvas.drawPath(
        Path()
          ..moveTo(right, _card.top)
          ..lineTo(right - _card.height, _card.bottom)
          ..lineTo(right - _card.height - band, _card.bottom)
          ..lineTo(right - band, _card.top)
          ..close(),
        Paint()..color = _palette[i],
      );
    }
    canvas.restore();
  }

  /// A scan line runs down the card and brackets each thing it recognises.
  void _scan(Canvas canvas) {
    final y = _card.top + _card.height * min(1, t * 1.5);
    const found = [
      Rect.fromLTWH(140, 56, 180, 200),
      Rect.fromLTWH(108, 322, 190, 46),
      Rect.fromLTWH(108, 374, 170, 26),
      Rect.fromLTWH(108, 400, 150, 26),
    ];
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (final r in found) {
      if (y < r.bottom) continue;
      const c = 12.0;
      canvas.drawPath(
        Path()
          ..moveTo(r.left, r.top + c)
          ..lineTo(r.left, r.top)
          ..lineTo(r.left + c, r.top)
          ..moveTo(r.right - c, r.top)
          ..lineTo(r.right, r.top)
          ..lineTo(r.right, r.top + c)
          ..moveTo(r.right, r.bottom - c)
          ..lineTo(r.right, r.bottom)
          ..lineTo(r.right - c, r.bottom)
          ..moveTo(r.left + c, r.bottom)
          ..lineTo(r.left, r.bottom)
          ..lineTo(r.left, r.bottom - c),
        line,
      );
    }
    if (t * 1.5 < 1) {
      canvas.drawRect(
        Rect.fromLTRB(_card.left, max(_card.top, y - 60), _card.right, y),
        Paint()..color = colors.three.withAlpha(130),
      );
      canvas.drawRect(
        Rect.fromLTWH(_card.left - 18, y - 2, _card.width + 36, 5),
        Paint()..color = ink,
      );
    }
  }

  /// Contacts fly in from every side and land on the card.
  void _import(Canvas canvas, Size size) {
    final center = _card.center;
    for (var i = 0; i < 12; i++) {
      final delay = i * .045;
      final p = ((t - delay) / .5).clamp(0.0, 1.0);
      if (p == 0 || p == 1) continue;
      final angle = i / 12 * 2 * pi + .3;
      final far = Offset(cos(angle), sin(angle)) * 300;
      final eased = Curves.easeInCubic.transform(p);
      final at = center + far * (1 - eased);
      final r = 22 * (1 - eased * .5);
      canvas.drawCircle(at, r, Paint()..color = _palette[i % 4]);
      canvas.drawCircle(
          at,
          r,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5);
      final person = Paint()..color = ink;
      canvas.drawCircle(at.translate(0, -r * .22), r * .26, person);
      canvas.drawArc(
          Rect.fromCenter(
              center: at.translate(0, r * .58), width: r * 1.1, height: r),
          pi,
          pi,
          true,
          person);
    }
  }

  /// The card hops and shards burst out from behind it.
  void _publish(Canvas canvas, Size size) {
    final random = Random(7);
    final out = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < 34; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final reach = 170 + random.nextDouble() * 190;
      final s = (10 + random.nextDouble() * 22) * (1 - t);
      final at = _card.center +
          Offset(cos(angle), sin(angle)) * reach * out +
          Offset(0, 90 * t * t);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(angle + t * 5);
      final shard = Path()
        ..moveTo(-s, -s * .6)
        ..lineTo(s, 0)
        ..lineTo(-s * .4, s)
        ..close();
      canvas.drawPath(shard, Paint()..color = _palette[i % 4]);
      canvas.drawPath(
          shard,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_AbilityPainter old) =>
      old.t != t || old.ability != ability || old.colors != colors;
}
