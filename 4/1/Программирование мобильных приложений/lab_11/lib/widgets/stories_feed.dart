import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/social_bloc.dart';
import '../bloc/social_event.dart';
import '../bloc/social_state.dart';
import '../models/social_models.dart';
import 'path_image.dart';
import 'story.dart';

class StoriesFeed extends StatelessWidget {
  const StoriesFeed({super.key, this.isTextOn = true});

  final bool isTextOn;

  Future<void> _addStory(BuildContext context, SocialUser user) async {
    final controller = TextEditingController();
    final path = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Новая история'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Путь к изображению или URL',
            hintText: 'assets/postsAndStor/6.jpg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Опубликовать'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (path == null || path.isEmpty || !context.mounted) return;
    final story = SocialStory(
      id: 'story_${DateTime.now().microsecondsSinceEpoch}',
      userId: user.id,
      userName: user.name,
      avatarPath: user.avatarPath,
      imagePath: path,
      createdAtMillis: DateTime.now().millisecondsSinceEpoch,
    );
    context.read<SocialBloc>().add(StorySaved(story));
  }

  Future<void> _deleteStory(BuildContext context, SocialStory story) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить историю?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Удалить')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<SocialBloc>().add(StoryDeleted(story.id));
    }
  }

  void _showStory(BuildContext context, SocialStory story) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 500,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PathImage(path: story.imagePath),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withValues(alpha: 0.5), Colors.transparent, Colors.black45],
                  ),
                ),
              ),
              Positioned(
                top: 16,
                left: 16,
                child: Row(
                  children: [
                    UserAvatar(imagePath: story.avatarPath, name: story.userName, radius: 20),
                    const SizedBox(width: 10),
                    Text(story.userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SocialBloc, SocialState>(
      builder: (context, social) {
        final currentUser = social.activeUser;
        final stories = social.stories.toList()
          ..sort((a, b) => b.createdAtMillis.compareTo(a.createdAtMillis));

        return Padding(
          padding: const EdgeInsets.only(top: 0, left: 20),
          child: Column(
            children: [
              if (isTextOn)
                const Row(
                  children: [
                    Text('Discover', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                    SizedBox(width: 20),
                    Text('Following', style: TextStyle(color: Colors.grey, fontSize: 24)),
                  ],
                ),
              const SizedBox(height: 10),
              SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(15),
                      onTap: () => _addStory(context, currentUser),
                      child: Container(
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                        width: 105,
                        child: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  const SizedBox.expand(),
                                  Center(child: UserAvatar(imagePath: currentUser.avatarPath, name: currentUser.name, radius: 30)),
                                  Center(
                                    child: Transform.translate(
                                      offset: const Offset(0, 25),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(15),
                                          color: Colors.cyanAccent,
                                          border: Border.all(color: Colors.white, width: 2),
                                        ),
                                        child: const Icon(Icons.add, size: 20, color: Colors.grey),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(isTextOn ? 'Your Story' : 'Add Story', style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                    for (final story in stories)
                      GestureDetector(
                        onLongPress: story.userId == currentUser.id
                            ? () => _deleteStory(context, story)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: SizedBox(
                            width: 105,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(15),
                                  onTap: () => _showStory(context, story),
                                  child: PathImage(
                                    path: story.imagePath,
                                    borderRadius: BorderRadius.circular(15),
                                    icon: Icons.photo_camera_outlined,
                                  ),
                                ),
                                Positioned(
                                  top: 7,
                                  left: 7,
                                  child: UserAvatar(
                                    imagePath: story.avatarPath,
                                    name: story.userName,
                                    radius: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (stories.any((story) => story.userId == currentUser.id))
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Нажми и удерживай свою историю, чтобы удалить её.',
                        style: TextStyle(fontSize: 10, color: Colors.blueGrey)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
