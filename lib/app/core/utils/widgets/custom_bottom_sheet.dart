import 'package:flutter/material.dart';

class CustomBottomSheet extends StatelessWidget {
  final String? title;
  final Widget child;
  final Color? backgroundColor;
  final EdgeInsets padding;
  final bool isDismissible;
  final bool enableDrag;
  final double? height;
  final List<Widget>? actions;
  final bool showDragHandle;

  const CustomBottomSheet({
    super.key,
    this.title,
    required this.child,
    this.backgroundColor,
    this.padding = const EdgeInsets.all(16),
    this.isDismissible = true,
    this.enableDrag = true,
    this.height,
    this.actions,
    this.showDragHandle = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showDragHandle) _buildDragHandle(theme),

          if (title != null) ...[
            const SizedBox(height: 8),
            Center(child: Text(title!, style: theme.textTheme.titleLarge)),
            const SizedBox(height: 16),
          ],

          Flexible(child: child),

          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: actions!),
          ],
        ],
      ),
    );
  }

  Widget _buildDragHandle(ThemeData theme) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(top: 8, bottom: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withOpacity(0.3),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    required Widget child,
    Color? backgroundColor,
    EdgeInsets padding = const EdgeInsets.all(16),
    bool isDismissible = true,
    bool enableDrag = true,
    double? height,
    List<Widget>? actions,
    bool showDragHandle = true,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      builder:
          (context) => CustomBottomSheet(
            title: title,
            child: child,
            backgroundColor: backgroundColor,
            padding: padding,
            height: height,
            actions: actions,
            showDragHandle: showDragHandle,
          ),
    );
  }
}
