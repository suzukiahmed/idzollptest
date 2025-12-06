import 'package:flutter/material.dart';
import 'package:accordion/accordion.dart';

Widget expansionTile(String header, Widget widget, IconData? icon, bool isOpen,
    Color headerColor,
    {TextStyle? style, Color? iconColor}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
    child: Material(
      elevation: 1,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: Accordion(
          paddingListHorizontal: 0,
          headerBackgroundColorOpened: Colors.black54,
          scaleWhenAnimating: false,
          openAndCloseAnimation: true,
          headerPadding:
              const EdgeInsets.symmetric(vertical: 7, horizontal: 20),
          paddingListBottom: 0,
          paddingListTop: 0,
          contentBorderRadius: 8,
          contentBackgroundColor: Colors.white,
          headerBorderRadius: 8,
          disableScrolling: true,
          children: [
            AccordionSection(
              isOpen: isOpen,
              leftIcon: Icon(
                icon,
                color: iconColor ?? Colors.white,
              ),
              headerBackgroundColor: headerColor,
              header: Text(
                header,
                style: style ?? const TextStyle(color: Colors.white),
              ),
              content: widget,
              paddingBetweenClosedSections: 0,
              paddingBetweenOpenSections: 0,
              contentHorizontalPadding: 20,
              contentBorderWidth: 0,
            ),
          ]),
    ),
  );
}
