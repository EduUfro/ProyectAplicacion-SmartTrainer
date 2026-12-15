import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

Widget page(String title, List<Widget> children) =>
    ListView(padding: const EdgeInsets.all(20), children: [
      Text(title,
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      ...children
    ]);

Widget panel(Widget child) => Card(
    color: AppColors.card,
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(padding: const EdgeInsets.all(16), child: child));

Widget action(String label, VoidCallback f) =>
    FilledButton(onPressed: f, child: Text(label));

Widget field(TextEditingController c, String label, {bool numeric = false}) =>
    Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
            controller: c,
            keyboardType: numeric
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            decoration: InputDecoration(
                labelText: label, border: const OutlineInputBorder())));
