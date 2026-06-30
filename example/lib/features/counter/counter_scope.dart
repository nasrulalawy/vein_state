import 'package:vein_state/vein_state.dart';

class CounterScope {
  final count = Cell(0);
  late final Branch<bool> isEven = Branch(() => count.value.isEven);
  late final Branch<String> parity = Branch(
    () => isEven.value ? 'Genap' : 'Ganjil',
  );

  void increment() => count.value++;

  void decrement() => count.value--;

  void incrementBy(int delta) {
    commit(() {
      count.value = count.value + delta;
    });
  }
}
