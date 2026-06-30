import 'package:flutter/material.dart';
import 'package:vein_state/vein_state.dart';

import 'counter_scope.dart';

class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = VeinRoot.draw<CounterScope>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Counter')),
      body: Center(
        child: VeinView(
          builder: (context) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${scope.count.value}',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  scope.parity.value,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'inc',
            onPressed: scope.increment,
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'dec',
            onPressed: scope.decrement,
            child: const Icon(Icons.remove),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'inc5',
            onPressed: () => scope.incrementBy(5),
            child: const Text('+5'),
          ),
        ],
      ),
    );
  }
}
