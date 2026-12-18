import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../models/app_user.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.radius = 28});

  final AppUser user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final photo = user.photoUrl;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      backgroundImage: photo == null || photo.isEmpty
          ? null
          : CachedNetworkImageProvider(photo),
      child: photo == null || photo.isEmpty
          ? Text(
              user.initials,
              style: TextStyle(fontSize: radius * 0.7),
            )
          : null,
    );
  }
}
