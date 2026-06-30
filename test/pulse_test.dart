import 'package:flutter_test/flutter_test.dart';
import 'package:vein_state/vein_state.dart';

void main() {
  test('Pulse re-runs when feed changes', () {
    final count = Cell(0);
    var runs = 0;

    final stop = Pulse(() {
      runs++;
      count.value;
    });

    expect(runs, 1);
    count.value = 1;
    expect(runs, 2);

    stop();
    count.value = 2;
    expect(runs, 2);
  });
}
