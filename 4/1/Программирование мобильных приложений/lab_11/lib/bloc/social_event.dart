import 'package:equatable/equatable.dart';

import '../models/social_models.dart';

abstract class SocialEvent extends Equatable {
  const SocialEvent();
}

class SocialDataRequested extends SocialEvent {
  const SocialDataRequested();
  @override
  List<Object?> get props => [];
}

class UsersSnapshotReceived extends SocialEvent {
  const UsersSnapshotReceived(this.users, {required this.fromCache});
  final List<SocialUser> users;
  final bool fromCache;
  @override
  List<Object?> get props => [users, fromCache];
}

class PostsSnapshotReceived extends SocialEvent {
  const PostsSnapshotReceived(this.posts, {required this.fromCache});
  final List<SocialPost> posts;
  final bool fromCache;
  @override
  List<Object?> get props => [posts, fromCache];
}

class StoriesSnapshotReceived extends SocialEvent {
  const StoriesSnapshotReceived(this.stories, {required this.fromCache});
  final List<SocialStory> stories;
  final bool fromCache;
  @override
  List<Object?> get props => [stories, fromCache];
}

class FavoritesSnapshotReceived extends SocialEvent {
  const FavoritesSnapshotReceived(this.favorites, {required this.fromCache});
  final List<FavoriteEntry> favorites;
  final bool fromCache;
  @override
  List<Object?> get props => [favorites, fromCache];
}

class FirestoreStreamFailed extends SocialEvent {
  const FirestoreStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class PostSaved extends SocialEvent {
  const PostSaved(this.post, {this.isUpdate = false});
  final SocialPost post;
  final bool isUpdate;
  @override
  List<Object?> get props => [post.id, post.authorId, post.text, post.createdAtMillis, isUpdate];
}

class PostDeleted extends SocialEvent {
  const PostDeleted(this.postId);
  final String postId;
  @override
  List<Object?> get props => [postId];
}

class FavoriteToggled extends SocialEvent {
  const FavoriteToggled({
    required this.userId,
    required this.postId,
    required this.isCurrentlyFavorite,
  });
  final String userId;
  final String postId;
  final bool isCurrentlyFavorite;
  @override
  List<Object?> get props => [userId, postId, isCurrentlyFavorite];
}

class StorySaved extends SocialEvent {
  const StorySaved(this.story);
  final SocialStory story;
  @override
  List<Object?> get props => [story.id, story.userId, story.imagePath];
}

class StoryDeleted extends SocialEvent {
  const StoryDeleted(this.storyId);
  final String storyId;
  @override
  List<Object?> get props => [storyId];
}

class UserProfileUpdated extends SocialEvent {
  const UserProfileUpdated({
    required this.name,
    required this.handle,
    required this.bio,
  });
  final String name;
  final String handle;
  final String bio;
  @override
  List<Object?> get props => [name, handle, bio];
}

class RemoteConfigChanged extends SocialEvent {
  const RemoteConfigChanged({required this.likeEnabled, required this.feedColor});
  final bool likeEnabled;
  final String feedColor;
  @override
  List<Object?> get props => [likeEnabled, feedColor];
}

class FcmTokenChanged extends SocialEvent {
  const FcmTokenChanged(this.token);
  final String token;
  @override
  List<Object?> get props => [token];
}

class RealtimeConnectionChanged extends SocialEvent {
  const RealtimeConnectionChanged(this.connected);
  final bool connected;
  @override
  List<Object?> get props => [connected];
}
