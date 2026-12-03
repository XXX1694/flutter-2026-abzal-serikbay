import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CounterModel extends ChangeNotifier {
  int count = 0;

  void increment() {
    count++;
    notifyListeners();
  }
}

class CounterOne extends StatelessWidget {
  const CounterOne({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CounterModel(),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Counter')),
          body: Center(child: Text('${context.watch<CounterModel>().count}')),
          floatingActionButton: FloatingActionButton(
            onPressed: context.read<CounterModel>().increment,
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ChangeNotifierProvider.value(
                  value: context.read<CounterModel>(),
                  child: const CounterTwo(),
                ),
              ),
            ),
            child: const Text('Second screen'),
          ),
        ),
      ),
    );
  }
}

class CounterTwo extends StatelessWidget {
  const CounterTwo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Same count')),
      body: Center(child: Text('${context.watch<CounterModel>().count}')),
      floatingActionButton: FloatingActionButton(
        onPressed: context.read<CounterModel>().increment,
        child: const Icon(Icons.add),
      ),
    );
  }
}
