import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/social_bloc.dart';
import '../bloc/social_event.dart';
import '../bloc/social_state.dart';
import '../models/social_models.dart';
import 'favorite_posts_screen.dart';
import 'firebase_diagnostics_screen.dart';
import 'post_editor_screen.dart';

class SocialManagementScreen extends StatelessWidget {
  const SocialManagementScreen({super.key});

  Future<void> _createPost(BuildContext context) async {
    final actor = context.read<SocialBloc>().state.activeUser;
    final post = await Navigator.of(context).push<SocialPost>(
      MaterialPageRoute(builder: (_) => PostEditorScreen(actor: actor)),
    );
    if (post == null || !context.mounted) return;
    context.read<SocialBloc>().add(PostSaved(post));
  }

  Future<void> _editPost(BuildContext context, SocialPost post) async {
    final actor = context.read<SocialBloc>().state.activeUser;
    final changed = await Navigator.of(context).push<SocialPost>(
      MaterialPageRoute(
        builder: (_) => PostEditorScreen(actor: actor, existingPost: post),
      ),
    );
    if (changed == null || !context.mounted) return;
    context.read<SocialBloc>().add(PostSaved(changed, isUpdate: true));
  }

  Future<void> _deletePost(BuildContext context, SocialPost post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить публикацию?'),
        content: const Text('Документ будет удалён из Cloud Firestore.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<SocialBloc>().add(PostDeleted(post.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SocialBloc, SocialState>(
      builder: (context, social) {
        final activeUser = social.activeUser;
        final posts = social.posts.toList()
          ..sort((a, b) => b.createdAtMillis.compareTo(a.createdAtMillis));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Управление'),
            actions: [
              IconButton(
                tooltip: 'Создать публикацию',
                onPressed: () => _createPost(context),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(activeUser.name.isEmpty ? '?' : activeUser.name[0].toUpperCase()),
                  ),
                  title: Text(activeUser.name),
                  subtitle: Text('${activeUser.email}\n${activeUser.roleLabel}'),
                  isThreeLine: true,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Публикации можно создавать от своего имени. Редактировать и удалять чужие публикации может только администратор или менеджер.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FavoritePostsScreen()),
                ),
                icon: const Icon(Icons.favorite_border),
                label: const Text('Открыть избранное'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FirebaseDiagnosticsScreen()),
                ),
                icon: const Icon(Icons.cloud_outlined),
                label: const Text('Диагностика Firebase и офлайн-кеша'),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text('Публикации', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  Text('${posts.length}', style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 8),
              if (posts.isEmpty)
                const ListTile(title: Text('Публикаций пока нет. Создай первую.'))
              else
                for (final post in posts)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.article_outlined),
                      title: Text(post.authorName, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        post.text.isEmpty ? 'Публикация с изображениями' : post.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: (post.authorId == activeUser.id || activeUser.canManagePosts)
                          ? Wrap(
                              spacing: 0,
                              children: [
                                IconButton(
                                  tooltip: 'Редактировать',
                                  onPressed: () => _editPost(context, post),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  tooltip: 'Удалить',
                                  onPressed: () => _deletePost(context, post),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            )
                          : null,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
