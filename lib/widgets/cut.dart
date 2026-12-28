import 'package:flutter/material.dart';

import '../theme/loadout.dart';
import '../theme/type.dart';

/// The site's one shape: a rectangle with two opposite corners cut off.
BeveledRectangleBorder cutShape(double cut, {BorderSide side = BorderSide.none}) =>
    BeveledRectangleBorder(
      side: side,
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(cut),
        bottomLeft: Radius.circular(cut),
      ),
    );

/// A button whose fill slashes across on hover or keyboard focus.
class CutButton extends StatefulWidget {
  const CutButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.solid = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool solid;

  @override
  State<CutButton> createState() => _CutButtonState();
}

class _CutButtonState extends State<CutButton> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final base = widget.solid ? ink : paper;
    final fill = widget.solid ? paper : ink;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: _hover || _focus ? 1 : 0),
      duration: Duration(milliseconds: still ? 0 : 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => Material(
        color: base,
        clipBehavior: Clip.antiAlias,
        shape: cutShape(14, side: const BorderSide(color: ink, width: 2)),
        child: InkWell(
          onTap: widget.onPressed,
          onHover: (v) => setState(() => _hover = v),
          onFocusChange: (v) => setState(() => _focus = v),
          child: CustomPaint(
            painter: _SlashFill(t, fill),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              child: Text(
                widget.label,
                style: body(17, strong: true, color: Color.lerp(fill, base, t)!),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlashFill extends CustomPainter {
  _SlashFill(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t == 0) return;
    final reach = (size.width + size.height) * t;
    canvas.drawPath(
      Path()
        ..lineTo(reach, 0)
        ..lineTo(reach - size.height, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_SlashFill old) => old.t != t || old.color != color;
}

/// The angled seam between two coloured sections.
class Slash extends StatelessWidget {
  const Slash({super.key, required this.from, required this.to, this.flip = false});

  final Color from;
  final Color to;
  final bool flip;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.sizeOf(context).width < 700 ? 40 : 90,
        width: double.infinity,
        child: CustomPaint(painter: _SlashPainter(from, to, flip)),
      );
}

class _SlashPainter extends CustomPainter {
  _SlashPainter(this.from, this.to, this.flip);

  final Color from;
  final Color to;
  final bool flip;

  @override
  void paint(Canvas canvas, Size size) {
    // One extra pixel each way hides hairline gaps between sections.
    canvas.drawRect(
        Rect.fromLTRB(0, -1, size.width, size.height), Paint()..color = from);
    final left = flip ? 0.0 : size.height;
    final right = flip ? size.height : 0.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, left)
        ..lineTo(size.width, right)
        ..lineTo(size.width, size.height + 1)
        ..lineTo(0, size.height + 1)
        ..close(),
      Paint()..color = to,
    );
  }

  @override
  bool shouldRepaint(_SlashPainter old) =>
      old.from != from || old.to != to || old.flip != flip;
}
