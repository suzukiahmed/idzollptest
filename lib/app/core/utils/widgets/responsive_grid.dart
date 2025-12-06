import 'package:flutter/material.dart';

class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final int minItemsPerRow;
  final int maxItemsPerRow;
  final EdgeInsetsGeometry padding;
  final double minItemWidth;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    this.minItemsPerRow = 1,
    this.maxItemsPerRow = 6,
    this.padding = EdgeInsets.zero,
    this.minItemWidth = 150.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate how many items can fit per row
        final width = constraints.maxWidth;
        final itemsPerRow = _calculateItemsPerRow(width);

        return Padding(
          padding: padding,
          child: Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            alignment: WrapAlignment.start,
            children:
                children.map((widget) {
                  return SizedBox(
                    width:
                        (width - (spacing * (itemsPerRow - 1))) / itemsPerRow,
                    child: widget,
                  );
                }).toList(),
          ),
        );
      },
    );
  }

  int _calculateItemsPerRow(double availableWidth) {
    // Calculate how many items can fit based on minItemWidth
    int itemsPerWidth = (availableWidth / (minItemWidth + spacing)).floor();

    // Apply min/max constraints
    return itemsPerWidth.clamp(minItemsPerRow, maxItemsPerRow);
  }
}
