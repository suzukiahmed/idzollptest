import 'package:flutter/material.dart';

class BuildContainer extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry? padding;

  const BuildContainer({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 1,
      color: color,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: padding ?? const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1), // Customize as needed
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2), // Customize shadow position
            ),
          ],
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      ),
    );
  }
}
