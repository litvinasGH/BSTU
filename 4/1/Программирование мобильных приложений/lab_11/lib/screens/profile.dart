import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth/auth_bloc.dart';
import '../auth/auth_event.dart';
import '../bloc/social_bloc.dart';
import '../bloc/social_event.dart';
import '../bloc/social_state.dart';
import '../models/social_models.dart';
import '../widgets/myscaffold.dart';
import '../widgets/profileheader.dart';
import '../widgets/profileinfobox.dart';
import '../widgets/stories_feed.dart';
import '../widgets/feed.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.image, this.name});

  final String? name;
  final String? image;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(FirebaseAnalytics.instance.logEvent(name: 'profile_opened'));
  }

  Future<void> _editProfile(BuildContext context, SocialUser user) async {
    final name = TextEditingController(text: user.name);
    final handle = TextEditingController(text: user.handle);
    final bio = TextEditingController(text: user.bio);

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Редактировать профиль'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Имя'),
              ),
              TextField(
                controller: handle,
                decoration: const InputDecoration(labelText: 'Логин'),
              ),
              TextField(
                controller: bio,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'О себе'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    if (result == true && context.mounted) {
      context.read<SocialBloc>().add(
        UserProfileUpdated(name: name.text, handle: handle.text, bio: bio.text),
      );
    }
    name.dispose();
    handle.dispose();
    bio.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final social = context.watch<SocialBloc>().state;
    final user = social.activeUser;
    final isOwnProfile = widget.name == null;
    final displayName = widget.name ?? user.name;
    final displayImage = widget.image ?? user.avatarPath;

    return MyScaffold(
      isMenuVisible: false,
      children: [
        Profileheader(name: displayName),
        ProfileInfoBox(
          image: displayImage,
          name: displayName,
          handle: isOwnProfile ? user.handle : '',
          followers: user.followers,
          following: user.following,
        ),
        if (isOwnProfile) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Информация об аккаунте',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(icon: Icons.email_outlined, label: user.email),
                    _InfoRow(icon: Icons.badge_outlined, label: user.roleLabel),
                    _InfoRow(
                      icon: Icons.cloud_outlined,
                      label: social.realtimeConnected
                          ? 'Realtime Database: online'
                          : 'Realtime Database: нет соединения',
                    ),
                    _InfoRow(
                      icon: Icons.storage_outlined,
                      label: social.isFromCache
                          ? 'Firestore: данные из локального кеша'
                          : 'Firestore: синхронизировано с сервером',
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _editProfile(context, user),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Изменить профиль'),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () => context.read<AuthBloc>().add(
                        const SignOutRequested(),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text('Выйти из аккаунта'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const Padding(
          padding: EdgeInsets.only(top: 18),
          child: StoriesFeed(isTextOn: false),
        ),
        const PostFeed(isProfileDcreen: true),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 19, color: Colors.blueGrey),
          const SizedBox(width: 10),
          Expanded(child: Text(label.isEmpty ? 'Не указано' : label)),
        ],
      ),
    );
  }
}
