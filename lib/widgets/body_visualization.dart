import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';

/// Same 200 x 462 vector geometry as BodySVG in the Figma Make prototype.
Color muscleColor(double value) {
  final v = value.clamp(0.0, 1.0).toDouble();
  if (v == 0) return const Color(0xFF1E1E1E);
  return Color.fromARGB(
      255, (90 + v * 165).round(), (8 + v * 22).round(), (8 + v * 12).round());
}

class BodyVisualization extends StatelessWidget {
  final Map<String, double> intensities;
  final String? selectedGroup;
  final ValueChanged<String?> onSelected;
  final Set<String> warningGroups;
  final ValueChanged<String>? onWarning;

  // Badge centers in the same 200 x 462 coordinate system as the body.
  static const _warningPositions = <String, Offset>{
    'shoulders': Offset(18, 64),
    'chest': Offset(182, 110),
    'back': Offset(18, 153),
    'arms': Offset(182, 205),
    'core': Offset(18, 230),
    'legs': Offset(182, 322),
  };
  const BodyVisualization(
      {super.key,
      required this.intensities,
      required this.selectedGroup,
      required this.onSelected,
      this.warningGroups = const <String>{},
      this.onWarning});

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 200 / 462,
        child: LayoutBuilder(builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final scale = math.min(size.width / 200, size.height / 462);
          final origin = Offset(
              (size.width - 200 * scale) / 2, (size.height - 462 * scale) / 2);
          return Semantics(
            label:
                'Modelo corporal. Selecciona un músculo en el dibujo o en la lista.',
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (details) {
                    if (scale <= 0) return;
                    final p = (details.localPosition - origin) / scale;
                    String? group;
                    // Reverse order respects overlaps in the drawing.
                    for (final part in _parts.reversed) {
                      if (part.path.contains(p)) {
                        group = part.group;
                        break;
                      }
                    }
                    onSelected(group == selectedGroup ? null : group);
                  },
                  child: CustomPaint(
                      painter: _BodyPainter(intensities, selectedGroup)),
                ),
                if (onWarning != null)
                  for (final entry in _warningPositions.entries)
                    if (warningGroups.contains(entry.key))
                      _warningButton(
                          entry.key, entry.value, size, scale, origin),
              ],
            ),
          );
        }),
      );

  Widget _warningButton(
      String group, Offset anchor, Size size, double scale, Offset origin) {
    // Keep the tap target within the model even on narrow phones.
    final target = math.min(44.0, scale * 68);
    final center = origin + anchor * scale;
    final left = (center.dx - target / 2)
        .clamp(0.0, math.max(0.0, size.width - target))
        .toDouble();
    final top = (center.dy - target / 2)
        .clamp(0.0, math.max(0.0, size.height - target))
        .toDouble();
    final badgeSize = math.min(24.0, target * .65);
    return Positioned(
      left: left,
      top: top,
      width: target,
      height: target,
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: 'Carga semanal elevada: ${groups[group] ?? group}',
        onPressed: () => onWarning?.call(group),
        icon: Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            color: const Color(0xFFFFC107),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF191919), width: 1.5),
          ),
          child: Icon(Icons.priority_high_rounded,
              size: badgeSize * .72, color: Colors.black),
        ),
      ),
    );
  }
}

class _Part {
  final String? group;
  final Path path;
  _Part(this.group, this.path);
}

// Rotate sampled cubic ellipse control points exactly as the SVG transform.
Path _ellipse(double cx, double cy, double rx, double ry,
    [double degrees = 0]) {
  final angle = degrees * math.pi / 180;
  final c = math.cos(angle), s = math.sin(angle);
  Offset p(double x, double y) =>
      Offset(cx + x * c - y * s, cy + x * s + y * c);
  const k = 0.5522847498307936;
  final path = Path();
  final start = p(rx, 0);
  path.moveTo(start.dx, start.dy);
  void curve(Offset a, Offset b, Offset end) =>
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
  curve(p(rx, ry * k), p(rx * k, ry), p(0, ry));
  curve(p(-rx * k, ry), p(-rx, ry * k), p(-rx, 0));
  curve(p(-rx, -ry * k), p(-rx * k, -ry), p(0, -ry));
  curve(p(rx * k, -ry), p(rx, -ry * k), p(rx, 0));
  return path..close();
}

final List<_Part> _parts = [
  _Part(
      'back',
      Path()
        ..moveTo(54, 96)
        ..quadraticBezierTo(44, 116, 43, 152)
        ..quadraticBezierTo(43, 184, 52, 206)
        ..lineTo(62, 202)
        ..quadraticBezierTo(54, 182, 54, 152)
        ..quadraticBezierTo(54, 120, 62, 100)
        ..close()),
  _Part(
      'back',
      Path()
        ..moveTo(146, 96)
        ..quadraticBezierTo(156, 116, 157, 152)
        ..quadraticBezierTo(157, 184, 148, 206)
        ..lineTo(138, 202)
        ..quadraticBezierTo(146, 182, 146, 152)
        ..quadraticBezierTo(146, 120, 138, 100)
        ..close()),
  _Part('arms', _ellipse(40, 134, 13, 42, 5)),
  _Part('arms', _ellipse(160, 134, 13, 42, -5)),
  _Part('arms', _ellipse(34, 212, 11, 36, 3)),
  _Part('arms', _ellipse(166, 212, 11, 36, -3)),
  _Part(null, _ellipse(30, 257, 9, 11)),
  _Part(null, _ellipse(170, 257, 9, 11)),
  _Part('legs', _ellipse(74, 280, 24, 44)),
  _Part('legs', _ellipse(126, 280, 24, 44)),
  _Part('legs', _ellipse(71, 374, 14, 36)),
  _Part('legs', _ellipse(129, 374, 14, 36)),
  _Part(null, _ellipse(73, 328, 18, 11)),
  _Part(null, _ellipse(127, 328, 18, 11)),
  _Part(
      null,
      Path()
        ..moveTo(54, 406)
        ..quadraticBezierTo(50, 410, 50, 415)
        ..quadraticBezierTo(51, 421, 71, 421)
        ..quadraticBezierTo(84, 421, 85, 414)
        ..quadraticBezierTo(86, 409, 82, 406)
        ..close()),
  _Part(
      null,
      Path()
        ..moveTo(118, 406)
        ..quadraticBezierTo(114, 409, 115, 414)
        ..quadraticBezierTo(116, 421, 129, 421)
        ..quadraticBezierTo(150, 421, 150, 415)
        ..quadraticBezierTo(150, 410, 146, 406)
        ..close()),
  _Part(
      null,
      Path()
        ..moveTo(58, 218)
        ..quadraticBezierTo(52, 224, 52, 238)
        ..lineTo(148, 238)
        ..quadraticBezierTo(148, 224, 142, 218)
        ..quadraticBezierTo(124, 212, 100, 212)
        ..quadraticBezierTo(76, 212, 58, 218)
        ..close()),
  _Part(
      'core',
      Path()
        ..moveTo(56, 158)
        ..quadraticBezierTo(52, 168, 52, 183)
        ..lineTo(52, 205)
        ..quadraticBezierTo(53, 214, 65, 216)
        ..lineTo(135, 216)
        ..quadraticBezierTo(147, 214, 148, 205)
        ..lineTo(148, 183)
        ..quadraticBezierTo(148, 168, 144, 158)
        ..quadraticBezierTo(128, 152, 100, 152)
        ..quadraticBezierTo(72, 152, 56, 158)
        ..close()),
  _Part(
      'chest',
      Path()
        ..moveTo(60, 75)
        ..lineTo(140, 75)
        ..quadraticBezierTo(152, 75, 153, 86)
        ..lineTo(153, 150)
        ..quadraticBezierTo(151, 158, 141, 160)
        ..lineTo(59, 160)
        ..quadraticBezierTo(49, 158, 47, 150)
        ..lineTo(47, 86)
        ..quadraticBezierTo(48, 75, 60, 75)
        ..close()),
  _Part('shoulders', _ellipse(46, 90, 20, 17, -18)),
  _Part('shoulders', _ellipse(154, 90, 20, 17, 18)),
  _Part(
      null,
      Path()
        ..moveTo(90, 56)
        ..quadraticBezierTo(90, 70, 90, 72)
        ..quadraticBezierTo(100, 75, 110, 72)
        ..quadraticBezierTo(110, 70, 110, 56)
        ..quadraticBezierTo(100, 54, 90, 56)
        ..close()),
  _Part(null, _ellipse(75, 28, 5, 8)),
  _Part(null, _ellipse(125, 28, 5, 8)),
  _Part(null, _ellipse(100, 27, 26, 27)),
  // Cardio: original heart at (100, 113), visible even without activity.
  _Part(
      'cardio',
      Path()
        ..moveTo(100, 109)
        ..cubicTo(98, 105, 92, 105, 92, 111)
        ..cubicTo(92, 117, 100, 123, 100, 123)
        ..cubicTo(100, 123, 108, 117, 108, 111)
        ..cubicTo(108, 105, 102, 105, 100, 109)
        ..close()),
];

class _BodyPainter extends CustomPainter {
  final Map<String, double> intensities;
  final String? selected;
  _BodyPainter(this.intensities, this.selected);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 200, size.height / 462);
    if (scale <= 0) return;
    canvas.save();
    canvas.translate(
        (size.width - 200 * scale) / 2, (size.height - 462 * scale) / 2);
    canvas.scale(scale);
    for (final part in _parts) {
      final group = part.group;
      final v = group == null ? 0.0 : (intensities[group] ?? 0.0);
      final active = group != null && group == selected;
      final color = muscleColor(v);
      if (v > 0 || active) {
        canvas.drawPath(
            part.path,
            Paint()
              ..color = (active ? orange : color).withAlpha(active ? 130 : 95)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, active ? 5 : 3));
      }
      canvas.drawPath(part.path, Paint()..color = color);
      canvas.drawPath(
          part.path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = active ? 2 : 1
            ..color = active ? orange : const Color(0xFF393939));
    }
    // Detail lines from the original chest and abdominal vector.
    final line = Paint()
      ..color = const Color(0x44000000)
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(100, 78), const Offset(100, 103), line);
    canvas.drawLine(const Offset(100, 125), const Offset(100, 158), line);
    if ((intensities['core'] ?? 0) > 0 || selected == 'core') {
      for (final y in [172.0, 188.0, 205.0]) {
        canvas.drawLine(Offset(68, y), Offset(132, y), line);
      }
      canvas.drawLine(const Offset(100, 161), const Offset(100, 215), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BodyPainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.intensities != intensities;
}
