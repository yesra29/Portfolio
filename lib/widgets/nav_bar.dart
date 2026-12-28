import 'package:flutter/material.dart';

import '../theme/loadout.dart';
import '../theme/type.dart';
import 'section.dart';

/// Stays at the top; the line under it fills as you scroll.
class NavBar extends StatelessWidget {
  const NavBar({
    super.key,
    required this.scroll,
    required this.links,
    required this.onTop,
  });

  final ScrollController scroll;
  final Map<String, VoidCallback> links;
  final VoidCallback onTop;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return Material(
      color: paper,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: narrow ? 8 : 28, vertical: 8),
            child: Row(
              children: [
                TextButton(
                  onPressed: onTop,
                  style: _style,
                  child: Text('Yesra Fatima', style: display(28)),
                ),
                const Spacer(),
                if (narrow)
                  PopupMenuButton<VoidCallback>(
                    tooltip: 'Open menu',
                    icon: const Icon(Icons.menu, color: ink),
                    color: paper,
                    onSelected: (go) => go(),
                    itemBuilder: (context) => [
                      for (final link in links.entries)
                        PopupMenuItem(
                          value: link.value,
                          child: Text(link.key, style: body(18, strong: true)),
                        ),
                    ],
                  )
                else
                  for (final link in links.entries)
                    TextButton(
                      onPressed: link.value,
                      style: _style,
                      child: Text(link.key, style: body(17, strong: true)),
                    ),
              ],
            ),
          ),
          SizedBox(
            height: 5,
            width: double.infinity,
            child: CustomPaint(
              painter: _Progress(scroll, LoadoutScope.of(context).hero),
            ),
          ),
        ],
      ),
    );
  }

  static final _style = TextButton.styleFrom(
    foregroundColor: ink,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    shape: const BeveledRectangleBorder(
      borderRadius: BorderRadius.only(
        topRight: Radius.circular(8),
        bottomLeft: Radius.circular(8),
      ),
    ),
  );
}

class _Progress extends CustomPainter {
  _Progress(this.scroll, this.track) : super(repaint: scroll);

  final ScrollController scroll;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = track);
    if (!scroll.hasClients || !scroll.position.hasContentDimensions) return;
    final max = scroll.position.maxScrollExtent;
    if (max <= 0) return;
    final done = (scroll.offset / max).clamp(0.0, 1.0);
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width * done, size.height), Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Progress old) =>
      old.track != track || old.scroll != scroll;
}
