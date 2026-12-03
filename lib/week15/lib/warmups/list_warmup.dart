import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

abstract interface class ItemRepository {
  Future<List<String>> getAll();
}

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({this.fail = false, this.empty = false});
  final bool fail;
  final bool empty;

  @override
  Future<List<String>> getAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (fail) throw Exception('down');
    return empty ? [] : ['Apple', 'Banana', 'Cherry'];
  }
}

sealed class ListState {
  const ListState();
}

class Loading extends ListState {
  const Loading();
}

class Failed extends ListState {
  const Failed();
}

class Empty extends ListState {
  const Empty();
}

class Loaded extends ListState {
  const Loaded(this.items);
  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repo);
  final ItemRepository _repo;
  ListState state = const Loading();

  Future<void> load() async {
    state = const Loading();
    notifyListeners();
    try {
      final items = await _repo.getAll();
      state = items.isEmpty ? const Empty() : Loaded(items);
    } on Exception {
      state = const Failed();
    }
    notifyListeners();
  }
}

class ListWarmup extends StatefulWidget {
  const ListWarmup({super.key});

  @override
  State<ListWarmup> createState() => _ListWarmupState();
}

class _ListWarmupState extends State<ListWarmup> {
  bool _fail = true;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      key: ValueKey(_fail),
      create: (_) => ItemsModel(FakeItemRepository(fail: _fail))..load(),
      child: Consumer<ItemsModel>(
        builder: (context, m, _) => Scaffold(
          appBar: AppBar(
            title: const Text('List'),
            actions: [
              Switch(value: _fail, onChanged: (v) => setState(() => _fail = v)),
            ],
          ),
          body: switch (m.state) {
            Loading() => const Center(child: CircularProgressIndicator()),
            Failed() => Center(
              child: FilledButton(
                onPressed: m.load,
                child: const Text('Retry'),
              ),
            ),
            Empty() => const Center(child: Text('Nothing here')),
            Loaded(:final items) => ListView(
              children: [for (final i in items) ListTile(title: Text(i))],
            ),
          },
        ),
      ),
    );
  }
}
