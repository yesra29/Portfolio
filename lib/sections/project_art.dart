import 'dart:math';

import 'package:flutter/material.dart';

import '../data/content.dart';
import '../theme/loadout.dart';
import '../widgets/motion.dart';

/// A small looping drawing of what each project does.
class ProjectArt extends StatelessWidget {
  const ProjectArt({super.key, required this.art, required this.active});

  final Art art;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = LoadoutScope.of(context);
    return RepaintBoundary(
      child: Loop(
        active: active,
        duration: const Duration(seconds: 8),
        builder: (context, t) => CustomPaint(
          size: Size.infinite,
          painter: _ArtPainter(art, t, colors),
        ),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.art, this.t, this.colors) : super(repaint: t);

  final Art art;
  final Animation<double> t;
  final Loadout colors;

  final _fill = Paint()..color = ink;
  final _paper = Paint()..color = paper;
  final _line = Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..strokeJoin = StrokeJoin.miter;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // Every drawing is made on a 480 x 260 board, then scaled to fit.
    final scale = min(size.width / 480, size.height / 260);
    canvas.translate(
        (size.width - 480 * scale) / 2, (size.height - 260 * scale) / 2);
    canvas.scale(scale);
    switch (art) {
      case Art.feed:
        _feed(canvas);
      case Art.onboarding:
        _onboarding(canvas);
      case Art.navBar:
        _navBar(canvas);
      case Art.wallpapers:
        _wallpapers(canvas);
      case Art.map:
        _map(canvas);
    }
    canvas.restore();
  }

  Path _cut(Rect r, double c) => cutPath(r, c);

  void _box(Canvas canvas, Rect r, double c, Paint fill) {
    final path = _cut(r, c);
    canvas.drawPath(path, fill);
    canvas.drawPath(path, _line);
  }

  /// A blog post writes itself.
  void _feed(Canvas canvas) {
    _box(canvas, const Rect.fromLTWH(90, 24, 300, 212), 26, _paper);
    const rows = [150.0, 240.0, 220.0, 232.0, 120.0];
    var typed = min(1.0, t.value * 1.25) * rows.reduce((a, b) => a + b);
    var y = 54.0;
    for (final (i, width) in rows.indexed) {
      final w = min(typed, width);
      final h = i == 0 ? 20.0 : 10.0;
      if (w > 0) {
        canvas.drawRect(
          Rect.fromLTWH(120, y, w, h),
          Paint()..color = i == 0 ? ink : ink.withAlpha(90),
        );
      }
      final writing = typed > 0 && typed <= width;
      if (writing || (i == rows.length - 1 && typed > width)) {
        if ((t.value * 24).floor().isEven) {
          canvas.drawRect(Rect.fromLTWH(120 + w + 5, y - 4, 4, h + 8), _fill);
        }
      }
      typed -= width;
      y += i == 0 ? 42 : 28;
    }
  }

  /// Onboarding screens slide past on a phone.
  void _onboarding(Canvas canvas) {
    const phone = Rect.fromLTWH(172, 12, 136, 236);
    _box(canvas, phone.translate(9, 9), 22, _fill);
    _box(canvas, phone, 22, _paper);
    final steps = t.value * 3;
    final hold = steps.floor();
    final slide = Curves.easeInOutCubic
        .transform(((steps - hold - .6) / .4).clamp(0.0, 1.0));
    canvas.save();
    canvas.clipPath(_cut(phone.deflate(2), 20));
    final tints = [colors.two, colors.three, colors.hero];
    for (var i = 0; i < 2; i++) {
      final page = (hold + i) % 3;
      final x = phone.left + (i - slide) * phone.width;
      canvas.drawRect(Rect.fromLTWH(x, phone.top, phone.width + 1, 146),
          Paint()..color = tints[page]);
      final c = Offset(x + phone.width / 2, phone.top + 78);
      switch (page) {
        case 0:
          canvas.drawCircle(c, 32, _paper);
          canvas.drawCircle(c, 32, _line);
        case 1:
          _box(canvas, Rect.fromCenter(center: c, width: 64, height: 64), 18,
              _paper);
        default:
          final tri = Path()
            ..moveTo(c.dx, c.dy - 36)
            ..lineTo(c.dx + 38, c.dy + 30)
            ..lineTo(c.dx - 38, c.dy + 30)
            ..close();
          canvas.drawPath(tri, _paper);
          canvas.drawPath(tri, _line);
      }
      canvas.drawRect(
          Rect.fromLTWH(x + 28, phone.top + 164, 80, 11), _fill);
      canvas.drawRect(Rect.fromLTWH(x + 38, phone.top + 183, 60, 7),
          Paint()..color = ink.withAlpha(90));
    }
    canvas.restore();
    for (var i = 0; i < 3; i++) {
      final near = 1 - ((hold + slide) % 3 - i).abs().clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromCenter(
            center: Offset(phone.center.dx + (i - 1) * 20, phone.bottom - 24),
            width: 7 + 9 * near,
            height: 7),
        _fill,
      );
    }
    canvas.drawPath(_cut(phone, 22), _line);
  }

  /// A bottom navigation bar with its marker hopping between tabs.
  void _navBar(Canvas canvas) {
    const bar = Rect.fromLTWH(60, 120, 360, 84);
    _box(canvas, bar.translate(9, 9), 24, _fill);
    _box(canvas, bar, 24, _paper);
    final steps = t.value * 4;
    final from = steps.floor() % 4;
    final to = (from + 1) % 4;
    final move = Curves.easeInOutCubic
        .transform(((steps - steps.floor() - .55) / .45).clamp(0.0, 1.0));
    double center(int i) => bar.left + 45 + i * 90;
    final x = center(from) + (center(to) - center(from)) * move;
    final y = bar.center.dy - 30 - sin(move * pi) * 34;
    _box(canvas, Rect.fromCenter(center: Offset(x, y), width: 66, height: 66),
        18, Paint()..color = colors.hero);
    for (var i = 0; i < 4; i++) {
      final near = 1 - ((x - center(i)).abs() / 60).clamp(0.0, 1.0);
      final c = Offset(center(i), bar.center.dy - 30 * near);
      _icon(canvas, i, c);
    }
  }

  void _icon(Canvas canvas, int i, Offset c) {
    switch (i) {
      case 0:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 14, c.dy)
            ..lineTo(c.dx, c.dy - 14)
            ..lineTo(c.dx + 14, c.dy)
            ..lineTo(c.dx + 14, c.dy + 13)
            ..lineTo(c.dx - 14, c.dy + 13)
            ..close(),
          _line,
        );
      case 1:
        canvas.drawCircle(c.translate(-3, -3), 10, _line);
        canvas.drawLine(c.translate(5, 5), c.translate(14, 14), _line);
      case 2:
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 10, c.dy - 14)
            ..lineTo(c.dx + 10, c.dy - 14)
            ..lineTo(c.dx + 10, c.dy + 14)
            ..lineTo(c.dx, c.dy + 5)
            ..lineTo(c.dx - 10, c.dy + 14)
            ..close(),
          _line,
        );
      default:
        canvas.drawCircle(c.translate(0, -7), 7, _line);
        canvas.drawArc(
            Rect.fromCenter(center: c.translate(0, 14), width: 28, height: 24),
            pi,
            pi,
            true,
            _line);
    }
  }

  /// Columns of abstract wallpapers scroll in opposite directions.
  void _wallpapers(Canvas canvas) {
    const w = 84.0, h = 118.0, gap = 14.0;
    final tints = [colors.hero, colors.one, colors.two, paper];
    for (var col = 0; col < 5; col++) {
      final loop = (h + gap) * 4;
      final shift = (col.isEven ? t.value : 1 - t.value) * loop;
      for (var row = -1; row < 7; row++) {
        final y = row * (h + gap) - shift + (col * 37) % 90;
        if (y > 260 || y < -h) continue;
        final r = Rect.fromLTWH(3 + col * (w + gap), y, w, h);
        final kind = (row + 4 + col) % 4;
        _box(canvas, r, 14, Paint()..color = tints[kind]);
        canvas.save();
        canvas.clipPath(_cut(r, 14));
        final accent = Paint()..color = tints[(kind + 1) % 4];
        switch (kind) {
          case 0:
            canvas.drawCircle(r.center, 26, accent);
          case 1:
            canvas.drawPath(
                Path()
                  ..moveTo(r.left, r.bottom)
                  ..lineTo(r.right, r.top + 30)
                  ..lineTo(r.right, r.bottom)
                  ..close(),
                accent);
          case 2:
            canvas.drawPath(
                Path()
                  ..moveTo(r.center.dx, r.top + 20)
                  ..lineTo(r.right - 14, r.center.dy)
                  ..lineTo(r.center.dx, r.bottom - 20)
                  ..lineTo(r.left + 14, r.center.dy)
                  ..close(),
                accent);
          default:
            for (var i = 0; i < 3; i++) {
              canvas.drawRect(
                  Rect.fromLTWH(r.left, r.top + 18 + i * 32, w, 14), accent);
            }
        }
        canvas.restore();
        canvas.drawPath(_cut(r, 14), _line);
      }
    }
  }

  /// A route draws itself across town and drops pins along the way.
  void _map(Canvas canvas) {
    const map = Rect.fromLTWH(50, 18, 380, 224);
    canvas.drawPath(_cut(map, 28), _paper);
    canvas.save();
    canvas.clipPath(_cut(map, 28));
    canvas.drawRect(const Rect.fromLTWH(76, 44, 84, 58),
        Paint()..color = colors.one);
    canvas.drawRect(const Rect.fromLTWH(276, 146, 110, 66),
        Paint()..color = colors.two);
    canvas.drawPath(
        Path()
          ..moveTo(330, 10)
          ..lineTo(384, 10)
          ..lineTo(440, 96)
          ..lineTo(440, 150)
          ..close(),
        Paint()..color = colors.three);
    final street = Paint()
      ..color = ink.withAlpha(38)
      ..strokeWidth = 7;
    for (final x in [66.0, 172.0, 264.0, 398.0]) {
      canvas.drawLine(Offset(x, 0), Offset(x - 12, 260), street);
    }
    for (final y in [34.0, 114.0, 134.0, 222.0]) {
      canvas.drawLine(Offset(0, y), Offset(480, y - 8), street);
    }
    final route = Path()
      ..moveTo(92, 206)
      ..lineTo(98, 124)
      ..lineTo(214, 120)
      ..lineTo(210, 190)
      ..lineTo(330, 182)
      ..lineTo(338, 70);
    final metric = route.computeMetrics().first;
    final drawn = metric.length * min(1.0, t.value * 1.4);
    canvas.drawPath(
      metric.extractPath(0, drawn),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    canvas.restore();
    canvas.drawPath(_cut(map, 28), _line);
    for (final (i, stop) in [0.02, 0.42, 0.68, 1.0].indexed) {
      final at = metric.length * stop;
      if (drawn < at) continue;
      final p = metric.getTangentForOffset(at)!.position;
      final since = ((drawn - at) / 40).clamp(0.0, 1.0);
      final drop = stop == 1.0 ? 0.0 : (1 - since) * -26;
      _pin(canvas, p.translate(0, drop), i.isEven ? colors.hero : colors.two);
    }
  }

  void _pin(Canvas canvas, Offset tip, Color color) {
    final pin = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - 14, tip.dy - 20)
      ..lineTo(tip.dx - 14, tip.dy - 38)
      ..lineTo(tip.dx + 14, tip.dy - 38)
      ..lineTo(tip.dx + 14, tip.dy - 20)
      ..close();
    canvas.drawPath(pin, Paint()..color = color);
    canvas.drawPath(pin, _line);
    canvas.drawRect(
        Rect.fromCenter(center: tip.translate(0, -27), width: 9, height: 9),
        _fill);
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.colors != colors || old.art != art;
}

/// The site's cut-corner rectangle, as a path for painters.
Path cutPath(Rect r, double c) => Path()
  ..moveTo(r.left, r.top)
  ..lineTo(r.right - c, r.top)
  ..lineTo(r.right, r.top + c)
  ..lineTo(r.right, r.bottom)
  ..lineTo(r.left + c, r.bottom)
  ..lineTo(r.left, r.bottom - c)
  ..close();
