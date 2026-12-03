import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/message_view.dart';
import '../../core/widgets/offline_banner.dart';
import 'catalogue_model.dart';
import 'widgets/country_list.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final model = context.read<CatalogueModel>();
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => unawaited(model.search(text)),
    );
  }

  void _clear() {
    _debounce?.cancel();
    _search.clear();
    unawaited(context.read<CatalogueModel>().search(''));
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Countries')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              onSubmitted: (t) {
                _debounce?.cancel();
                unawaited(context.read<CatalogueModel>().search(t));
              },
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search countries',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          if (m.fromCache && !m.loading) OfflineBanner(onRetry: m.load),
          Expanded(child: _body(m)),
        ],
      ),
    );
  }

  Widget _body(CatalogueModel m) {
    if (m.loading) return const LoadingView();
    final error = m.error;
    if (error != null) return ErrorView(error, onRetry: m.load);
    if (m.items.isEmpty) {
      return MessageView(
        Icons.travel_explore,
        'No countries found',
        actionLabel: 'Clear search',
        onAction: _clear,
      );
    }
    return CountryList(m.items);
  }
}
