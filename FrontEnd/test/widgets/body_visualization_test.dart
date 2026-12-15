import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smartfit/widgets/body_visualization.dart';

void main() {
  group('muscleColor', () {
    test('debe devolver el color base cuando la intensidad es 0', () {
      final color = muscleColor(0);

      expect(color, const Color(0xFF1E1E1E));
    });

    test('debe devolver un color rojo con intensidad mínima positiva', () {
      final color = muscleColor(0.1);

      expect(color.red, greaterThan(90));
      expect(color.green, greaterThan(8));
      expect(color.blue, greaterThan(8));
    });

    test('debe devolver el color correspondiente a intensidad máxima', () {
      final color = muscleColor(1);

      expect(color, const Color.fromARGB(255, 255, 30, 20));
    });

    test('debe limitar intensidades superiores a 1', () {
      expect(muscleColor(2), muscleColor(1));
    });

    test('debe limitar intensidades inferiores a 0', () {
      expect(muscleColor(-1), muscleColor(0));
    });
  });

  group('BodyVisualization', () {
    late Map<String, double> intensities;
    late String? selectedGroup;

    setUp(() {
      intensities = {
        'chest': 0.8,
        'core': 0.5,
        'arms': 0.3,
        'legs': 0.6,
        'back': 0.4,
        'shoulders': 0.7,
        'cardio': 0.9,
      };

      selectedGroup = null;
    });

    Future<void> buildWidget(
        WidgetTester tester, {
          required ValueChanged<String?> onSelected,
        }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                height: 462,
                child: BodyVisualization(
                  intensities: intensities,
                  selectedGroup: selectedGroup,
                  onSelected: onSelected,
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('debe renderizar correctamente el widget', (tester) async {
      await buildWidget(
        tester,
        onSelected: (group) {},
      );

      expect(find.byType(BodyVisualization), findsOneWidget);
      expect(find.byType(GestureDetector), findsOneWidget);
      expect(find.byType(CustomPaint), findsNWidgets(2));
    });

    testWidgets('debe mostrar la descripción semántica', (tester) async {
      await buildWidget(
        tester,
        onSelected: (group) {},
      );

      expect(
        find.bySemanticsLabel(
          'Modelo corporal. Selecciona un músculo en el dibujo o en la lista.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('debe seleccionar cardio al tocar el corazón', (tester) async {
      String? result;

      await buildWidget(
        tester,
        onSelected: (group) {
          result = group;
        },
      );

      final position = tester.getTopLeft(
        find.byType(GestureDetector),
      );

      await tester.tapAt(position + const Offset(100, 113));
      await tester.pump();

      expect(result, 'cardio');
    });

    testWidgets('debe deseleccionar un grupo previamente seleccionado',
            (tester) async {
          selectedGroup = 'cardio';

          String? result = 'cardio';

          await buildWidget(
            tester,
            onSelected: (group) {
              result = group;
            },
          );

          final position = tester.getTopLeft(
            find.byType(GestureDetector),
          );

          await tester.tapAt(position + const Offset(100, 113));
          await tester.pump();

          expect(result, isNull);
        });
  });
}
