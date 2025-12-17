import 'package:flutter/material.dart';

class ProfileWidget extends StatelessWidget {
  final String name;
  final String avatarUrl;
  const ProfileWidget({super.key, required this.name, required this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(backgroundImage: AssetImage(avatarUrl), radius: 18),
        const SizedBox(width: 8),
        Text(
          name,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
