import 'package:flutter/material.dart';

class CardDealListModel {
  final Widget icon;
  final String title;
  final String titleValue;
  final String subtitle1;
  final String subtitle1Value;
  final String? subtitle2;
  final String? subtitle2Value;
  final bool? isActive;
  String operator = '-';

  CardDealListModel({
    this.isActive,
    required this.operator,
    required this.title,
    required this.titleValue,
    required this.subtitle1,
    required this.subtitle1Value,
    this.subtitle2,
    this.subtitle2Value,
    required this.icon,
  });
}
