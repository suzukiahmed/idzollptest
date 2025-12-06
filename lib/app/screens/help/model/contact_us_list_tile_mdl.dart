import 'package:flutter/widgets.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ContactTileListModel {
  ContactTileListModel(
      {required this.title,
      required this.number,
      required this.icon,
      required this.color,
      this.description});
  final String title;
  final String number;
  final IconData icon;
  final Color color;
  final String? description;
}
