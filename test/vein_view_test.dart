import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vein_state/vein_state.dart';

void main() {
  testWidgets('VeinView rebuilds when Cell flows', (tester) async {
    final count = Cell(0);

    await tester.pumpWidget(
      MaterialApp(
        home: VeinView(
          builder: (context) => Text('${count.value}'),
        ),
      ),
    );

    expect(find.text('0'), findsOneWidget);

    count.value = 5;
    await tester.pump();

    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('VeinView allows inherited widgets in builder', (tester) async {
    final count = Cell(0);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(),
        home: VeinView(
          builder: (context) => Text(
            '${count.value}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );

    expect(find.text('0'), findsOneWidget);

    count.value = 3;
    await tester.pump();

    expect(find.text('3'), findsOneWidget);
  });
}
