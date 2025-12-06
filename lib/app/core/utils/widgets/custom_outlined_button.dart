import 'package:flutter/material.dart';

class CustomOutlinedButton extends StatelessWidget {
  final bool isActive;
  final String title;
  final Function() onPressed;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeTitleColor;
  final Color inactiveTitleColor;

  const CustomOutlinedButton({
    super.key,
    required this.isActive,
    required this.title,
    required this.onPressed,
    this.activeColor = const Color(0xFF1A5C7F),
    this.inactiveColor = Colors.transparent,
    this.activeTitleColor = Colors.white,
    this.inactiveTitleColor = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onPressed();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        decoration: BoxDecoration(
          color: isActive ? activeColor : inactiveColor,
          border: Border.all(
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(4.0),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12.0,
            color: isActive ? activeTitleColor : inactiveTitleColor,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
