import 'package:flutter/material.dart';

class MenuModel {
  String icon;
  String title;
  String route;
  bool isBlocked;
  bool isNotSubscribe;
  bool isLanguage;
  Color? iconColor;
  /// SVG shapes of the line icon shown on the menu page (see ProfileIcons).
  String? iconShapes;
  /// Which list of the menu page the entry belongs to (0 catalog, 1 marketing, 2 operations, 3 account).
  int group;
  bool isLogout;

  MenuModel({
    required this.icon, required this.title, required this.route, this.isBlocked = false, this.isNotSubscribe = false,
    this.iconColor, this.isLanguage = false, this.iconShapes, this.group = 0, this.isLogout = false,
  });
}
