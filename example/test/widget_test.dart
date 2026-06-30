import 'package:example/app_config.dart';
import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vein_state/vein_state.dart';

void main() {
  setUp(() {
    VeinPool.root.plant<AppConfig>(const AppConfig());
  });

  tearDown(() {
    VeinPool.root.uproot<AppConfig>();
  });

  testWidgets('Home page shows demo entries', (tester) async {
    await tester.pumpWidget(const VeinDemoApp());
    expect(find.text('Counter'), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
  });
}
