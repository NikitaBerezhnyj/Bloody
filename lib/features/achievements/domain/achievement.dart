import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final bool achieved;
  final int? level;

  /// Donations counted towards [level].
  final int count;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.achieved,
    this.level,
    this.count = 0,
  });
}
