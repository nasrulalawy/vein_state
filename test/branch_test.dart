import 'package:flutter_test/flutter_test.dart';
import 'package:vein_state/vein_state.dart';

void main() {
  test('Branch recomputes when feed changes', () {
    final count = Cell(2);
    final doubled = Branch(() => count.value * 2);

    expect(doubled.value, 4);

    count.value = 3;
    expect(doubled.value, 6);
  });

  test('Branch notifies listeners on feed flow', () {
    final count = Cell(1);
    final doubled = Branch(() => count.value * 2);
    var flows = 0;

    doubled.attach(() => flows++);
    expect(doubled.value, 2);

    count.value = 2;
    expect(flows, 1);
    expect(doubled.value, 4);
  });
}
