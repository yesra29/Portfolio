import 'package:flutter/material.dart';

import '../data/content.dart';
import '../theme/loadout.dart';
import '../theme/type.dart';
import '../widgets/cut.dart';
import '../widgets/motion.dart';
import '../widgets/open_link.dart';
import '../widgets/section.dart';
import 'project_art.dart';

/// Pick a project the way you would pick a map: slanted tiles, one open at a
/// time.
class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  int _open = 0;

  void _select(int i) => setState(() => _open = i);

  @override
  Widget build(BuildContext context) {
    final colors = LoadoutScope.of(context);
    final tints = [colors.hero, colors.one, colors.two, colors.three, colors.hero];
    return Section(
      color: paper,
      title: 'Projects',
      child: InView(
        builder: (context, visible) => isNarrow(context)
            ? Column(
                children: [
                  for (final (i, project) in projects.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _StackedTile(
                        project: project,
                        tint: tints[i],
                        open: _open == i,
                        visible: visible,
                        onTap: () => _select(i),
                      ),
                    ),
                ],
              )
            : _SlantedRow(
                open: _open,
                tints: tints,
                visible: visible,
                onSelect: _select,
              ),
      ),
    );
  }
}

const _slant = 56.0;
const _gap = 10.0;
const _rowHeight = 540.0;

class _SlantedRow extends StatelessWidget {
  const _SlantedRow({
    required this.open,
    required this.tints,
    required this.visible,
    required this.onSelect,
  });

  final int open;
  final List<Color> tints;
  final bool visible;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = Duration(milliseconds: still ? 0 : 520);
    return SizedBox(
      height: _rowHeight,
      child: LayoutBuilder(
        builder: (context, box) {
          final n = projects.length;
          // Tiles overlap by the slant so their angled edges sit side by side.
          final usable = box.maxWidth - _slant - _gap * (n - 1);
          final wide = usable * .56;
          final thin = (usable - wide) / (n - 1);
          double left(int i) =>
              i * (thin + _gap) + (i > open ? wide - thin : 0);
          return Stack(
            children: [
              for (var i = 0; i < n; i++)
                AnimatedPositioned(
                  key: ValueKey(i),
                  duration: duration,
                  curve: Curves.easeInOutCubic,
                  left: left(i),
                  width: (i == open ? wide : thin) + _slant,
                  top: 0,
                  bottom: 0,
                  child: _SlantedTile(
                    project: projects[i],
                    tint: tints[i],
                    open: i == open,
                    openWidth: wide + _slant,
                    visible: visible,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SlantClipper extends CustomClipper<Path> {
  const _SlantClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(_slant, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width - _slant, size.height)
    ..lineTo(0, size.height)
    ..close();

  // Clips both painting and taps, so overlapping corners go to the right tile.
  @override
  bool shouldReclip(_SlantClipper old) => false;
}

class _SlantedTile extends StatelessWidget {
  const _SlantedTile({
    required this.project,
    required this.tint,
    required this.open,
    required this.openWidth,
    required this.visible,
    required this.onTap,
  });

  final Project project;
  final Color tint;
  final bool open;
  final double openWidth;
  final bool visible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const fade = Duration(milliseconds: 240);
    return ClipPath(
      clipper: const _SlantClipper(),
      child: Material(
        color: tint,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              width: openWidth,
              height: 300,
              child: AnimatedOpacity(
                duration: fade,
                opacity: open ? 1 : 0,
                child: ProjectArt(art: project.art, active: open && visible),
              ),
            ),
            Positioned(
              left: _slant * .5,
              bottom: 26,
              width: openWidth - _slant * 1.6,
              child: IgnorePointer(
                ignoring: !open,
                child: ExcludeFocus(
                  excluding: !open,
                  child: ExcludeSemantics(
                    excluding: !open,
                    child: AnimatedOpacity(
                      duration: fade,
                      opacity: open ? 1 : 0,
                      child: _Details(project),
                    ),
                  ),
                ),
              ),
            ),
            if (!open)
              Positioned.fill(
                child: Semantics(
                  button: true,
                  label: 'Show ${project.name}',
                  excludeSemantics: true,
                  onTap: onTap,
                  child: InkWell(
                    onTap: onTap,
                    hoverColor: paper.withAlpha(110),
                    child: Center(
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Text(
                          project.name,
                          maxLines: 1,
                          softWrap: false,
                          style: display(50),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StackedTile extends StatelessWidget {
  const _StackedTile({
    required this.project,
    required this.tint,
    required this.open,
    required this.visible,
    required this.onTap,
  });

  final Project project;
  final Color tint;
  final bool open;
  final bool visible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: tint,
      clipBehavior: Clip.antiAlias,
      shape: cutShape(24),
      child: AnimatedSize(
        duration: Duration(milliseconds: still ? 1 : 380),
        curve: Curves.easeInOutCubic,
        alignment: Alignment.topCenter,
        child: open
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 230,
                    child: ProjectArt(art: project.art, active: visible),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: _Details(project),
                  ),
                ],
              )
            : Semantics(
                button: true,
                label: 'Show ${project.name}',
                excludeSemantics: true,
                onTap: onTap,
                child: InkWell(
                  onTap: onTap,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(26, 20, 26, 20),
                    child: Text(project.name, style: display(38)),
                  ),
                ),
              ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details(this.project);

  final Project project;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(color: paper, shape: cutShape(22)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 20, 26, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(project.name, style: display(44)),
            ),
            const SizedBox(height: 8),
            Text(project.about, style: body(17)),
            const SizedBox(height: 4),
            Text(project.tools, style: body(16, strong: true)),
            const SizedBox(height: 14),
            CutButton(
              label: project.linkLabel,
              solid: true,
              onPressed: () => openLink(project.url),
            ),
          ],
        ),
      ),
    );
  }
}
