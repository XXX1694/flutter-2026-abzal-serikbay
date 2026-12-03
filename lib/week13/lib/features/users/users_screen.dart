import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'widgets/offline_banner.dart';
import 'widgets/state_views.dart';
import 'widgets/user_list.dart';
import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: m.loading
          ? const LoadingView()
          : switch (m.error) {
              null => Column(
                children: [
                  if (m.fromCache) OfflineBanner(onRetry: m.load),
                  Expanded(
                    child: UserList([
                      for (final u in m.items)
                        if (city == null || u.address.city == city) u,
                    ]),
                  ),
                ],
              ),
              NoConnectionException() => Offline(onRetry: m.load),
              NotFoundException() ||
              UnauthorizedException() => const GenericError(),
              ServerException(:final status) => ServerError(
                status,
                onRetry: m.load,
              ),
              BadResponseException() => const GenericError(),
            },
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const NewUserScreen()),
        ),
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
