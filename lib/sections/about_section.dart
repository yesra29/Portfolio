import 'package:flutter/material.dart';

import '../data/content.dart';
import '../theme/loadout.dart';
import '../theme/type.dart';
import '../widgets/cut.dart';
import '../widgets/motion.dart';
import '../widgets/section.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final story = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'I like taking an app from an idea or a design to something people can use every day.',
          style: body(narrow ? 21 : 25),
        ),
        const SizedBox(height: 18),
        Text(
          'Away from work I play Valorant, which is where this site gets its angles and its ability bar.',
          style: body(18),
        ),
      ],
    );
    final kit = InView(
      once: true,
      builder: (context, seen) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What I work with', style: display(34)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (i, tool) in tools.indexed)
                Wipe(
                  show: seen,
                  order: i,
                  child: DecoratedBox(
                    decoration:
                        ShapeDecoration(color: paper, shape: cutShape(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      child: Text(tool, style: body(18, strong: true)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text('Learning Riverpod in depth while I build Raahi.',
              style: body(18)),
        ],
      ),
    );
    return Section(
      color: LoadoutScope.of(context).three,
      title: 'About',
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [story, const SizedBox(height: 40), kit],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: story),
                const SizedBox(width: 72),
                Expanded(child: kit),
              ],
            ),
    );
  }
}
