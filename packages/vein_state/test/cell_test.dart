import 'package:flutter_test/flutter_test.dart';
import 'package:vein_state/vein_state.dart';

void main() {
  test('Cell emits flow on value change', () {
    final count = Cell(0);
    var flows = 0;
    count.attach(() => flows++);

    count.value = 1;
    expect(flows, 1);
    expect(count.value, 1);
  });

  test('commit groups multiple writes into one flow', () {
    final a = Cell(0);
    final b = Cell(0);
    var flows = 0;

    void onFlow() => flows++;
    a.attach(onFlow);
    b.attach(onFlow);

    commit(() {
      a.value = 1;
      b.value = 2;
    });

    expect(flows, 1);
    expect(a.value, 1);
    expect(b.value, 2);
  });
}
