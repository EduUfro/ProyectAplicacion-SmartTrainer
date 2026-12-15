import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  const BottomNavigation(
      {super.key, required this.selectedIndex, required this.onSelected});

  static const _labels = ['Inicio', 'Entreno', 'Plan', 'Ejercicios', 'Cuenta'];
  static const _icons = [
    Icons.home_outlined,
    Icons.tune,
    Icons.calendar_month_outlined,
    Icons.menu_book_outlined,
    Icons.person_outline
  ];

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.background,
        child: DecoratedBox(
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFF262626)))),
          child: SafeArea(
              top: false,
              child: Row(children: [
                for (int i = 0; i < _labels.length; i++)
                  Expanded(child: _destination(i)),
              ])),
        ),
      );

  Widget _destination(int index) {
    final selected = index == selectedIndex;
    final color = selected ? orange : const Color(0xFF888888);
    return Semantics(
      button: true,
      selected: selected,
      label: _labels[index],
      child: InkWell(
          onTap: () => onSelected(index),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(3, 9, 3, 8),
            child: ExcludeSemantics(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 18,
                  height: 2,
                  decoration: BoxDecoration(
                      color: selected ? orange : Colors.transparent,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 4),
              Icon(_icons[index], size: 23, color: color),
              const SizedBox(height: 4),
              FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(_labels[index].toUpperCase(),
                      style: TextStyle(
                          color: color,
                          fontSize: 10,
                          letterSpacing: .2,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500))),
            ])),
          )),
    );
  }
}
