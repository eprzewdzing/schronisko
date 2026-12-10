import 'dart:math' as math;

import 'package:flutter/material.dart';

class StaffPlanCell {
  final int row;
  final int col;
  final int rowSpan;
  final int colSpan;
  final Widget child;

  const StaffPlanCell({
    required this.row,
    required this.col,
    this.rowSpan = 1,
    this.colSpan = 1,
    required this.child,
  });
}

class StaffPlanGrid extends StatelessWidget {
  final int rows;
  final int cols;
  final List<StaffPlanCell> cells;
  final double maxCellSize;
  final double gap;

  const StaffPlanGrid({
    super.key,
    required this.rows,
    required this.cols,
    required this.cells,
    this.maxCellSize = 140,
    this.gap = 4,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = math.min(constraints.maxWidth / cols, maxCellSize);

        return Center(
          child: SizedBox(
            width: cell * cols,
            height: cell * rows,
            child: Stack(
              children: cells.map((c) {
                return Positioned(
                  left: c.col * cell,
                  top: c.row * cell,
                  width: c.colSpan * cell,
                  height: c.rowSpan * cell,
                  child: Padding(
                    padding: EdgeInsets.all(gap),
                    child: c.child,
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}

class StaffPlanFrame extends StatelessWidget {
  final Widget child;
  final double wallWidth;

  const StaffPlanFrame({super.key, required this.child, this.wallWidth = 5});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            border: Border.all(color: scheme.outline, width: wallWidth),
            borderRadius: BorderRadius.circular(6),
          ),
          child: child,
        ),
        Container(
          width: 72,
          height: wallWidth + 2,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(4),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Wejście',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}