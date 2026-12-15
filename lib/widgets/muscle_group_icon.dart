import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Iconografía de los grupos musculares. Mantiene los identificadores del plan.
class MuscleGroupIcon extends StatelessWidget {
  final String group;
  final double size;
  const MuscleGroupIcon({super.key, required this.group, this.size = 24});

  static const assets = <String, String>{
    'chest': 'chest.svg',
    'back': 'back.svg',
    'shoulders': 'shoulders.svg',
    'arms': 'arms.svg',
    'core': 'core.svg',
    'legs': 'legs.svg',
    'cardio': 'cardio.svg',
    'rest': 'rest.svg',
  };

  @override
  Widget build(BuildContext context) {
    final file = assets[group];
    return ExcludeSemantics(
      child: file == null
          ? Icon(
              group == 'fullbody'
                  ? Icons.accessibility_new
                  : Icons.fitness_center,
              size: size,
              color: const Color(0xFFFF8A00),
            )
          : SvgPicture.asset(
              'assets/icons/muscles/$file',
              width: size,
              height: size,
              fit: BoxFit.contain,
            ),
    );
  }
}
