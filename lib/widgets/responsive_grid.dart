import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A simple fixed-column grid that keeps every card in a row the same height.
///
/// [Wrap] would leave ragged card bottoms; a [GridView] would force one aspect
/// ratio on cards with different amounts of text. This does neither.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    required this.columns,
    this.gap = 20,
  });

  final List<Widget> children;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];

    for (var start = 0; start < children.length; start += columns) {
      final slice = children.sublist(
        start,
        math.min(start + columns, children.length),
      );
      final isLastRow = start + columns >= children.length;

      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: isLastRow ? 0 : gap),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < columns; i++) ...[
                  if (i > 0) SizedBox(width: gap),
                  Expanded(
                    // Empty cells keep the last row's columns aligned.
                    child: i < slice.length ? slice[i] : const SizedBox(),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
