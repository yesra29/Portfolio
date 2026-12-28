import 'package:flutter/material.dart';

/// Repeats an animation while it is on screen, and holds a still frame for
/// people who have asked their device to reduce motion.
class Loop extends StatefulWidget {
  const Loop({
    super.key,
    required this.duration,
    required this.builder,
    this.active = true,
  });

  final Duration duration;
  final bool active;
  final Widget Function(BuildContext context, Animation<double> t) builder;

  @override
  State<Loop> createState() => _LoopState();
}

class _LoopState extends State<Loop> with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: widget.duration, value: .4);

  void _sync() {
    final run = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Loop old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// Tells its builder whether it is on screen. With [once] it stays true after
/// the first sighting, which suits entrances.
class InView extends StatefulWidget {
  const InView({super.key, required this.builder, this.once = false});

  final bool once;
  final Widget Function(BuildContext context, bool visible) builder;

  @override
  State<InView> createState() => _InViewState();
}

class _InViewState extends State<InView> {
  ScrollPosition? _position;
  bool _visible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted || (widget.once && _visible)) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    final margin = widget.once ? screen * .15 : 0.0;
    final now = top < screen - margin && top + box.size.height > 0;
    if (now != _visible) setState(() => _visible = now);
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _visible);
}

/// Uncovers its child from left to right behind an angled edge.
class Wipe extends StatelessWidget {
  const Wipe({super.key, required this.show, required this.child, this.order = 0});

  final bool show;
  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final total = 520 + order * 110;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: show ? 1 : 0),
      duration: Duration(milliseconds: total),
      curve: Interval(order * 110 / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => t == 1
          ? child!
          : ClipPath(clipper: _WipeClipper(t), child: child),
    );
  }
}

class _WipeClipper extends CustomClipper<Path> {
  _WipeClipper(this.t);

  final double t;

  @override
  Path getClip(Size size) {
    final reach = (size.width + size.height) * t;
    return Path()
      ..lineTo(reach, 0)
      ..lineTo(reach - size.height, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_WipeClipper old) => old.t != t;
}
