import 'package:flutter/material.dart';

enum ComponentCategory {
  general('通用'),
  interaction('交互'),
  feedback('反馈'),
  dataDisplay('数据展示');

  final String label;
  const ComponentCategory(this.label);
}

class ComponentItem {
  final String name;
  final String description;
  final IconData icon;
  final ComponentCategory category;
  final String route;

  const ComponentItem({
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.route,
  });
}
