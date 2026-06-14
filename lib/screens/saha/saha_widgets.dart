import 'package:flutter/material.dart';
import 'saha_colors.dart';

class SahaBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const SahaBadge({super.key, required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Color.fromRGBO(color.red, color.green, color.blue, 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: Color.fromRGBO(color.red, color.green, color.blue, 0.35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
        ],
        Text(label.toUpperCase(),
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: color)),
      ]),
    );
  }
}

Widget sahaSectionLabel(String text, IconData icon, Color color) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Color.fromRGBO(color.red, color.green, color.blue, 0.1),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 14, color: color),
      ),
      const SizedBox(width: 8),
      Text(text,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.2)),
      const SizedBox(width: 10),
      Expanded(child: Container(height: 0.5, color: SAC.border)),
    ]),
  );
}

InputDecoration sahaFieldDeco(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(fontSize: 12, color: SAC.txtSecond),
    prefixIcon: Icon(icon, size: 17, color: SAC.txtMuted),
    filled: true,
    fillColor: SAC.bgField,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: SAC.border)),
    enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: SAC.border)),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: SAC.steel, width: 1.5)),
    errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: SAC.alertRed)),
  );
}

Widget sahaCard({required List<Widget> children, EdgeInsets? padding}) {
  return Container(
    width: double.infinity,
    padding: padding ?? const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: SAC.bgCard,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: SAC.border),
      boxShadow: [
        BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2)),
      ],
    ),
    child:
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );
}
