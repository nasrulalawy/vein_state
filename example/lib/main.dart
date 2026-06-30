import 'package:flutter/material.dart';
import 'package:vein_state/vein_state.dart';

import 'app_config.dart';
import 'features/counter/counter_page.dart';
import 'features/counter/counter_scope.dart';
import 'features/todos/todos_page.dart';
import 'features/todos/todos_scope.dart';

void main() {
  VeinPool.root.plant<AppConfig>(const AppConfig());
  runApp(const VeinDemoApp());
}

class VeinDemoApp extends StatelessWidget {
  const VeinDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vein Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final config = VeinPool.root.draw<AppConfig>();

    return Scaffold(
      appBar: AppBar(
        title: VeinView(
          builder: (context) {
            final app = VeinRoot.draw<AppConfig>(context);
            return Text(app.appName);
          },
        ),
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'v${config.version} — global via VeinPool.root',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.exposure_plus_1),
            title: const Text('Counter'),
            subtitle: const Text('Cell, Branch, VeinView, VeinPool'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => VeinRoot(
                    pool: VeinPool()
                      ..plant<CounterScope>(CounterScope()),
                    child: const CounterPage(),
                  ),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.checklist),
            title: const Text('Todos'),
            subtitle: const Text('List Cell, Branch filter, Pulse, VeinPool'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => VeinRoot(
                    pool: VeinPool()
                      ..plant<TodosScope>(TodosScope()),
                    child: const TodosPage(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
