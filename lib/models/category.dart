import 'package:material_ui/material_ui.dart';

class CosmeticCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color tint;

  const CosmeticCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.tint,
  });
}
