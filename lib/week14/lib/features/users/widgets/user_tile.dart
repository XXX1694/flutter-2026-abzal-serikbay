import 'package:flutter/material.dart';

import '../user.dart';

class UserTile extends StatelessWidget {
  const UserTile(this.user, {super.key, required this.onTap});
  final User user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(user.name),
      subtitle: Text(
        [
          user.email,
          if (user.address.city.isNotEmpty) user.address.city,
        ].join(' · '),
      ),
      onTap: onTap,
    );
  }
}
