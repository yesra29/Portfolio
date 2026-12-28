import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/content.dart';
import '../theme/loadout.dart';
import '../theme/type.dart';
import '../widgets/cut.dart';
import '../widgets/motion.dart';
import '../widgets/open_link.dart';
import '../widgets/section.dart';
import '../widgets/shard_field.dart';
import 'ability.dart';
import 'contact_card.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key, required this.onSeeProjects});

  final VoidCallback onSeeProjects;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  final _pointer = ValueNotifier(Offset.zero);
  late final _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  Ability? _ability;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _play.addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() {});
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _play.dispose();
    _pointer.dispose();
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    // Leave browser shortcuts such as Ctrl+C alone.
    if (event is! KeyDownEvent ||
        !_visible ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return false;
    }
    for (final ability in Ability.values) {
      if (event.logicalKey == ability.key) {
        _use(ability);
        return true;
      }
    }
    return false;
  }

  void _use(Ability ability) {
    setState(() => _ability = ability);
    if (ability == Ability.redesign) LoadoutScope.next(context);
    if (!MediaQuery.disableAnimationsOf(context)) _play.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = LoadoutScope.of(context);
    final narrow = isNarrow(context);
    final card = ContactCard(pointer: _pointer, play: _play, ability: _ability);

    return InView(
      builder: (context, visible) {
        _visible = visible;
        return MouseRegion(
          onHover: (e) {
            final size = MediaQuery.sizeOf(context);
            _pointer.value = Offset(
              (e.position.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
              (e.position.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
            );
          },
          onExit: (_) => _pointer.value = Offset.zero,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: colors.hero)),
              Positioned.fill(
                child: ShardField(pointer: _pointer, active: visible),
              ),
              Section(
                color: Colors.transparent,
                child: narrow
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _intro(narrow),
                          const SizedBox(height: 28),
                          Center(child: card),
                          const SizedBox(height: 16),
                          _abilities(),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _intro(narrow),
                                const SizedBox(height: 48),
                                _abilities(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          Flexible(child: card),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _intro(bool narrow) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child:
                  Text('Yesra\nFatima', style: display(narrow ? 132 : 208)),
            ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Text(
              'Flutter developer in Bengaluru. I build mobile apps at Connct and lead mobile at Flutter Kanpur.',
              style: body(narrow ? 19 : 22),
            ),
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              CutButton(
                label: 'See projects',
                solid: true,
                onPressed: widget.onSeeProjects,
              ),
              CutButton(
                label: 'View resume',
                onPressed: () => openLink(Links.resume),
              ),
            ],
          ),
        ],
      );

  Widget _abilities() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final ability in Ability.values)
                _AbilityButton(
                  ability: ability,
                  play: _play,
                  playing: _ability == ability,
                  onPressed: () => _use(ability),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500, minHeight: 56),
            child: Semantics(
              liveRegion: true,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topLeft,
                  children: [...previous, if (current != null) current],
                ),
                child: Text(
                  _ability?.caption ??
                      'Pick an ability to see something I’ve built. On a keyboard, press C, Q, E or X.',
                  key: ValueKey(_ability),
                  style: body(17),
                ),
              ),
            ),
          ),
        ],
      );
}

class _AbilityButton extends StatelessWidget {
  const _AbilityButton({
    required this.ability,
    required this.play,
    required this.playing,
    required this.onPressed,
  });

  final Ability ability;
  final Animation<double> play;
  final bool playing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = LoadoutScope.of(context);
    final fill = colors.all[(ability.index + 1) % 4];
    return Semantics(
      button: true,
      label: '${ability.label}, key ${ability.keyLabel}',
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: paper,
        clipBehavior: Clip.antiAlias,
        shape: cutShape(14, side: const BorderSide(color: ink, width: 2)),
        child: InkWell(
          onTap: onPressed,
          hoverColor: fill.withAlpha(140),
          child: AnimatedBuilder(
            animation: play,
            // The fill drains while the ability plays, like a cooldown.
            builder: (context, child) => CustomPaint(
              painter: _Cooldown(
                  playing && play.isAnimating ? 1 - play.value : 0, fill),
              child: child,
            ),
            child: SizedBox(
              width: 74,
              height: 86,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(ability.icon, size: 26, color: ink),
                  const SizedBox(height: 4),
                  Text(ability.keyLabel, style: display(20)),
                  Text(ability.label, style: body(13, strong: true)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Cooldown extends CustomPainter {
  _Cooldown(this.left, this.color);

  final double left;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (left <= 0) return;
    canvas.drawRect(
      Rect.fromLTRB(0, size.height * (1 - left), size.width, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Cooldown old) => old.left != left || old.color != color;
}
