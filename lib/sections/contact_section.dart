import 'package:flutter/material.dart';

import '../data/content.dart';
import '../theme/loadout.dart';
import '../theme/type.dart';
import '../widgets/cut.dart';
import '../widgets/open_link.dart';
import '../widgets/section.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return Section(
      color: LoadoutScope.of(context).hero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('Need a Flutter developer on your team?',
                style: display(narrow ? 64 : 120)),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              CutButton(
                label: 'Email me',
                solid: true,
                onPressed: () => openLink(Links.email),
              ),
              CutButton(
                label: 'LinkedIn',
                onPressed: () => openLink(Links.linkedIn),
              ),
              CutButton(
                label: 'GitHub',
                onPressed: () => openLink(Links.github),
              ),
            ],
          ),
          SizedBox(height: narrow ? 56 : 88),
          Text(
            'Built with Flutter. A fan-made theme, not affiliated with Riot Games.',
            style: body(15),
          ),
        ],
      ),
    );
  }
}
