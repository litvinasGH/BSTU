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

class SocialStoreChanged extends SocialEvent {
  const SocialStoreChanged();

  @override
  List<Object?> get props => [];
}

class ActiveUserChanged extends SocialEvent {
  const ActiveUserChanged(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

class PostSaved extends SocialEvent {
  const PostSaved(this.post);

  final SocialPost post;

  @override
  List<Object?> get props => [
    post.id,
    post.authorId,
    post.authorName,
    post.avatarPath,
    post.createdAtMillis,
    post.subgroup,
    post.text,
    post.imagePaths,
  ];
}

class PostDeleted extends SocialEvent {
  const PostDeleted(this.postId);

  final String postId;

  @override
  List<Object?> get props => [postId];
}

class FavoriteToggled extends SocialEvent {
  const FavoriteToggled({required this.userId, required this.postId});

  final String userId;
  final String postId;

  @override
  List<Object?> get props => [userId, postId];
}

class HiveCompactionRequested extends SocialEvent {
  const HiveCompactionRequested();

  @override
  List<Object?> get props => [];
}

class HiveWrongKeyTestRequested extends SocialEvent {
  const HiveWrongKeyTestRequested();

  @override
  List<Object?> get props => [];
}
