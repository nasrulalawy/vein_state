import 'package:flutter_test/flutter_test.dart';
import 'package:vein_state/vein_state.dart';

void main() {
  test('throws CircularBranchError on circular dependency', () {
    late Branch<int> a;
    late Branch<int> b;

    a = Branch(() => b.value + 1);
    b = Branch(() => a.value + 1);

    expect(() => a.value, throwsA(isA<CircularBranchError>()));
  });
}
