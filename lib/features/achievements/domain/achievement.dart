import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool achieved;
  final int? level;

  final int donations;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.achieved,
    this.level,
    this.donations = 0,
  });
}
