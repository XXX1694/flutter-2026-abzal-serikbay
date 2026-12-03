import 'package:flutter/material.dart';

import 'warmups/counter.dart';
import 'warmups/form_warmup.dart';
import 'warmups/list_warmup.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interview Day',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const Home(),
    );
  }
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget w) =>
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));
    return Scaffold(
      appBar: AppBar(title: const Text('Warm-ups')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('1. Counter + second screen'),
            onTap: () => open(const CounterOne()),
          ),
          ListTile(
            title: const Text('2. List with four states'),
            onTap: () => open(const ListWarmup()),
          ),
          ListTile(
            title: const Text('3. Form with validators'),
            onTap: () => open(const FormWarmup()),
          ),
        ],
      ),
    );
  }
}
