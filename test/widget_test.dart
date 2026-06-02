import 'package:fin_tracker/ccomponents/my_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MyText renders provided value', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MyText(text: '123.45'),
        ),
      ),
    );

    expect(find.text('123.45'), findsOneWidget);
  });
}
