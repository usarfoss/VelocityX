import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velocity_x/velocity_x.dart';

void main() {
  group('VxTextTheme Tests', () {
    testWidgets('VxTextTheme provides default text style to VxTextBuilder', (WidgetTester tester) async {
      const defaultStyle = TextStyle(
        fontSize: 20,
        color: Colors.red,
        fontWeight: FontWeight.bold,
      );

      await tester.pumpWidget(
        VxTextTheme(
          defaultTextStyle: defaultStyle,
          child: MaterialApp(
            home: Scaffold(
              body: "Test Text".text.make(),
            ),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.byType(Text));
      expect(textWidget.style?.fontSize, 20);
      expect(textWidget.style?.color, Colors.red);
      expect(textWidget.style?.fontWeight, FontWeight.bold);
    });

    testWidgets('VxTextBuilder explicit style overrides VxTextTheme', (WidgetTester tester) async {
      const defaultStyle = TextStyle(
        fontSize: 20,
        color: Colors.red,
      );

      await tester.pumpWidget(
        VxTextTheme(
          defaultTextStyle: defaultStyle,
          child: MaterialApp(
            home: Scaffold(
              body: "Test Text".text.color(Colors.blue).make(),
            ),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.byType(Text));
      expect(textWidget.style?.color, Colors.blue);
      expect(textWidget.style?.fontSize, 20); // Should still inherit from theme
    });

    testWidgets('VxTextTheme.of returns correct theme', (WidgetTester tester) async {
      const defaultStyle = TextStyle(fontSize: 18);
      VxTextTheme? capturedTheme;

      await tester.pumpWidget(
        VxTextTheme(
          defaultTextStyle: defaultStyle,
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                capturedTheme = VxTextTheme.of(context);
                return Container();
              },
            ),
          ),
        ),
      );

      expect(capturedTheme, isNotNull);
      expect(capturedTheme!.defaultTextStyle.fontSize, 18);
    });

    testWidgets('VxTextTheme.of returns null when no theme present', (WidgetTester tester) async {
      VxTextTheme? capturedTheme;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              capturedTheme = VxTextTheme.of(context);
              return Container();
            },
          ),
        ),
      );

      expect(capturedTheme, isNull);
    });
  });
}