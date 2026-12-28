import 'package:flutter/material.dart';

import '../data/content.dart';
import '../theme/loadout.dart';
import '../theme/type.dart';
import '../widgets/motion.dart';
import '../widgets/section.dart';

class CommunitySection extends StatelessWidget {
  const CommunitySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Section(
      color: LoadoutScope.of(context).two,
      title: 'Community',
      child: InView(
        once: true,
        builder: (context, seen) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, moment) in moments.indexed)
              Wipe(show: seen, order: i * 2, child: _MomentRow(moment)),
          ],
        ),
      ),
    );
  }
}

class _MomentRow extends StatefulWidget {
  const _MomentRow(this.moment);

  final Moment moment;

  @override
  State<_MomentRow> createState() => _MomentRowState();
}

class _MomentRowState extends State<_MomentRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final m = widget.moment;
    final title = Semantics(
      header: true,
      child: Text(m.title, style: display(narrow ? 44 : 68)),
    );
    final about = Text(m.about, style: body(18));
    final date = Text(m.date, style: body(18, strong: true));
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.fromLTRB(
            _hover && !narrow ? 24 : 0, 22, 0, 24),
        decoration: BoxDecoration(
          color: _hover && !narrow ? paper : paper.withAlpha(0),
          border: const Border(top: BorderSide(color: ink, width: 3)),
        ),
        child: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  date,
                  const SizedBox(height: 6),
                  title,
                  const SizedBox(height: 8),
                  about,
                ],
              )
            : Row(
                children: [
                  SizedBox(width: 170, child: date),
                  Expanded(flex: 5, child: title),
                  Expanded(flex: 5, child: about),
                ],
              ),
      ),
    );
  }
}
