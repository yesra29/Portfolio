import 'package:flutter/material.dart';

const ink = Color(0xFF12343B);
const paper = Color(0xFFFBFDFC);

/// One pastel colour set. The Redesign ability swaps the whole site between
/// these.
@immutable
class Loadout {
  const Loadout(this.hero, this.one, this.two, this.three);

  final Color hero;
  final Color one;
  final Color two;
  final Color three;

  List<Color> get all => [hero, one, two, three];

  static Loadout lerp(Loadout a, Loadout b, double t) => Loadout(
        Color.lerp(a.hero, b.hero, t)!,
        Color.lerp(a.one, b.one, t)!,
        Color.lerp(a.two, b.two, t)!,
        Color.lerp(a.three, b.three, t)!,
      );
}

const loadouts = [
  Loadout(Color(0xFFFFB9B0), Color(0xFFB5EAD7), Color(0xFFFFE9A0),
      Color(0xFFB8DDFA)),
  Loadout(Color(0xFFAEE3DC), Color(0xFFFFD3B5), Color(0xFFF7BFD0),
      Color(0xFFFFF1B0)),
  Loadout(Color(0xFFFFE08F), Color(0xFFBFDDF5), Color(0xFFC5E8B7),
      Color(0xFFFFC4C4)),
  Loadout(Color(0xFFF7BFD6), Color(0xFFFFE5A8), Color(0xFFBDE3F2),
      Color(0xFFC9EBC5)),
];

class LoadoutScope extends StatefulWidget {
  const LoadoutScope({super.key, required this.child});

  final Widget child;

  static Loadout of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LoadoutData>()!.colors;

  static void next(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_LoadoutData>()!.state.next();

  @override
  State<LoadoutScope> createState() => LoadoutScopeState();
}

class LoadoutScopeState extends State<LoadoutScope>
    with SingleTickerProviderStateMixin {
  late final _change = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: 1,
  );
  int _index = 0;
  Loadout _from = loadouts.first;

  Loadout get _now => Loadout.lerp(_from, loadouts[_index],
      Curves.easeInOutCubic.transform(_change.value));

  void next() {
    _from = _now;
    _index = (_index + 1) % loadouts.length;
    _change.forward(from: 0);
  }

  @override
  void dispose() {
    _change.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _change,
        child: widget.child,
        builder: (context, child) =>
            _LoadoutData(colors: _now, state: this, child: child!),
      );
}

class _LoadoutData extends InheritedWidget {
  const _LoadoutData({
    required this.colors,
    required this.state,
    required super.child,
  });

  final Loadout colors;
  final LoadoutScopeState state;

  @override
  bool updateShouldNotify(_LoadoutData old) => old.colors != colors;
}
