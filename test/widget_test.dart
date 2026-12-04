import 'package:dormio/widgets/dormio_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DormioLogo renders without errors', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: DormioLogo(size: 48)),
        ),
      ),
    );

    expect(find.byType(DormioLogo), findsOneWidget);
  });
}