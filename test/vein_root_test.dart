import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vein_state/vein_state.dart';

void main() {
  testWidgets('VeinRoot.draw resolves from subtree pool', (tester) async {
    final pool = VeinPool()..plant<String>('local');

    await tester.pumpWidget(
      MaterialApp(
        home: VeinRoot(
          pool: pool,
          child: Builder(
            builder: (context) => Text(VeinRoot.draw<String>(context)),
          ),
        ),
      ),
    );

    expect(find.text('local'), findsOneWidget);
  });

  testWidgets('VeinRoot.draw falls back to VeinPool.root', (tester) async {
    VeinPool.root.plant<String>('global');

    addTearDown(() => VeinPool.root.uproot<String>());

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Text(VeinRoot.draw<String>(context)),
        ),
      ),
    );

    expect(find.text('global'), findsOneWidget);
  });

  testWidgets('nested VeinRoot prefers nearest pool', (tester) async {
    VeinPool.root.plant<String>('global');
    addTearDown(() => VeinPool.root.uproot<String>());

    final inner = VeinPool()..plant<String>('local');

    await tester.pumpWidget(
      MaterialApp(
        home: VeinRoot(
          pool: inner,
          child: Builder(
            builder: (context) => Text(VeinRoot.draw<String>(context)),
          ),
        ),
      ),
    );

    expect(find.text('local'), findsOneWidget);
  });

  testWidgets('VeinRoot.drawNamed resolves named planting', (tester) async {
    final pool = VeinPool()
      ..plantNamed<String>('named-value', name: 'tag');

    await tester.pumpWidget(
      MaterialApp(
        home: VeinRoot(
          pool: pool,
          child: Builder(
            builder: (context) =>
                Text(VeinRoot.drawNamed<String>(context, 'tag')),
          ),
        ),
      ),
    );

    expect(find.text('named-value'), findsOneWidget);
  });

  testWidgets('VeinRoot uproots pool on dispose', (tester) async {
    final pool = VeinPool();
    final scope = _TrackUproot();

    await tester.pumpWidget(
      MaterialApp(
        home: VeinRoot(
          pool: pool..plant<_TrackUproot>(scope),
          child: const SizedBox(),
        ),
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));

    expect(scope.uprooted, isTrue);
  });
}

class _TrackUproot implements Uprootable {
  bool uprooted = false;

  @override
  void onUproot() => uprooted = true;
}
