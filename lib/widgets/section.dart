import 'package:flutter/material.dart';

import '../theme/type.dart';

bool isNarrow(BuildContext context) => MediaQuery.sizeOf(context).width < 860;

/// A full-width band of colour with its content held to a readable measure.
class Section extends StatelessWidget {
  const Section({super.key, required this.color, required this.child, this.title});

  final Color color;
  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    return ColoredBox(
      color: color,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: narrow ? 20 : 40,
              vertical: narrow ? 44 : 72,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null) ...[
                  Semantics(
                    header: true,
                    child: Text(title!, style: display(narrow ? 60 : 96)),
                  ),
                  SizedBox(height: narrow ? 28 : 44),
                ],
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
