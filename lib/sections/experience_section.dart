import 'package:flutter/material.dart';

import '../data/content.dart';
import '../theme/loadout.dart';
import '../theme/type.dart';
import '../widgets/cut.dart';
import '../widgets/motion.dart';
import '../widgets/section.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return Section(
      color: LoadoutScope.of(context).one,
      title: 'Experience',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final job in jobs) ...[
            if (job != jobs.first) SizedBox(height: narrow ? 48 : 72),
            _JobView(job),
          ],
        ],
      ),
    );
  }
}

class _JobView extends StatelessWidget {
  const _JobView(this.job);

  final Job job;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(job.company, style: display(narrow ? 44 : 60)),
        ),
        const SizedBox(height: 10),
        Text(job.role, style: body(18, strong: true)),
        Text(job.dates, style: body(18)),
      ],
    );
    final points = InView(
      once: true,
      builder: (context, seen) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, point) in job.points.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Wipe(show: seen, order: i, child: _Point(point)),
            ),
        ],
      ),
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [heading, const SizedBox(height: 22), points],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 4, child: heading),
        const SizedBox(width: 40),
        Expanded(flex: 7, child: points),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point(this.point);

  final (String, String) point;

  @override
  Widget build(BuildContext context) {
    final (lead, detail) = point;
    return DecoratedBox(
      decoration: ShapeDecoration(color: paper, shape: cutShape(18)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(26, 16, 26, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lead, style: display(27).copyWith(height: 1.1)),
            const SizedBox(height: 2),
            Text(detail, style: body(17)),
          ],
        ),
      ),
    );
  }
}
