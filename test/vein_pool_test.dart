import 'package:flutter_test/flutter_test.dart';
import 'package:vein_state/vein_state.dart';

void main() {
  group('VeinPool', () {
    late VeinPool pool;

    setUp(() => pool = VeinPool());

    test('plant and draw singleton', () {
      pool.plant<String>('hello');
      expect(pool.draw<String>(), 'hello');
    });

    test('plantNamed and drawNamed', () {
      pool.plantNamed<String>('primary', name: 'primary');
      pool.plantNamed<String>('secondary', name: 'secondary');

      expect(pool.drawNamed<String>('primary'), 'primary');
      expect(pool.drawNamed<String>('secondary'), 'secondary');
    });

    test('plantFactory creates new instance each draw', () {
      var count = 0;
      pool.plantFactory<_Counter>(() => _Counter(count++));

      final a = pool.draw<_Counter>();
      final b = pool.draw<_Counter>();

      expect(a.id, 0);
      expect(b.id, 1);
      expect(identical(a, b), isFalse);
    });

    test('plantFactoryParam draws with parameter', () {
      pool.plantFactoryParam<String, int>((id) => 'item-$id');

      expect(pool.drawWith<String, int>(1), 'item-1');
      expect(pool.drawWith<String, int>(2), 'item-2');
    });

    test('plantLazy creates one instance', () {
      var count = 0;
      pool.plantLazy<_Counter>(() => _Counter(count++));

      final a = pool.draw<_Counter>();
      final b = pool.draw<_Counter>();

      expect(a.id, 0);
      expect(identical(a, b), isTrue);
    });

    test('uproot calls onUproot for Uprootable', () {
      final scope = _UprootableScope();
      pool.plant<_UprootableScope>(scope);

      pool.uproot<_UprootableScope>();

      expect(scope.uprooted, isTrue);
      expect(pool.isPlanted<_UprootableScope>(), isFalse);
    });

    test('uprootAll clears all plantings', () {
      pool.plant<String>('a');
      pool.plant<int>(1);

      pool.uprootAll();

      expect(pool.isPlanted<String>(), isFalse);
      expect(pool.isPlanted<int>(), isFalse);
    });

    test('draw throws when not planted', () {
      expect(() => pool.draw<String>(), throwsStateError);
    });

    test('plant throws when already planted', () {
      pool.plant<String>('a');
      expect(() => pool.plant<String>('b'), throwsStateError);
    });
  });
}

class _Counter {
  _Counter(this.id);
  final int id;
}

class _UprootableScope implements Uprootable {
  bool uprooted = false;

  @override
  void onUproot() => uprooted = true;
}
