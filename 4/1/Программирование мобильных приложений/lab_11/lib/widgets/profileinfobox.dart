import 'package:flutter/material.dart';

import 'path_image.dart';

class ProfileInfoBox extends StatelessWidget {
  const ProfileInfoBox({
    super.key,
    required this.image,
    required this.name,
    this.handle = '',
    this.followers = 0,
    this.following = 0,
  });

  final String name;
  final String image;
  final String handle;
  final int followers;
  final int following;

  @override
  Widget build(BuildContext context) {
    const numStyle = TextStyle(fontWeight: FontWeight.bold, fontSize: 20);
    const labelStyle = TextStyle(color: Colors.grey);
    return Padding(
      padding: const EdgeInsets.only(top: 36),
      child: Column(
        children: [
          UserAvatar(imagePath: image, name: name, radius: 65),
          const SizedBox(height: 18),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25)),
          if (handle.isNotEmpty) Text('@$handle', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(children: [Text('$followers', style: numStyle), const Text('Followers', style: labelStyle)]),
              Column(children: [Text('$following', style: numStyle), const Text('Following', style: labelStyle)]),
            ],
          ),
        ],
      ),
    );
  }
}
