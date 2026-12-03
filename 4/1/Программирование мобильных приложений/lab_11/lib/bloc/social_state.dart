import 'package:equatable/equatable.dart';

import '../models/social_models.dart';

enum SocialStatus { initial, loading, success, error }

class SocialState extends Equatable {
  const SocialState({
    this.status = SocialStatus.initial,
    this.users = const [],
    this.posts = const [],
    this.stories = const [],
    this.favorites = const [],
    this.activeUserId = '',
    this.fallbackUserName = 'Пользователь',
    this.fallbackUserEmail = '',
    this.fallbackAvatarPath = '',
    this.errorMessage,
    this.operationMessage,
    this.messageId = 0,
    this.isFromCache = false,
    this.likeEnabled = true,
    this.feedColor = '#2196F3',
    this.fcmToken,
    this.realtimeConnected = false,
  });

  final SocialStatus status;
  final List<SocialUser> users;
  final List<SocialPost> posts;
  final List<SocialStory> stories;
  final List<FavoriteEntry> favorites;
  final String activeUserId;
  final String fallbackUserName;
  final String fallbackUserEmail;
  final String fallbackAvatarPath;
  final String? errorMessage;
  final String? operationMessage;
  final int messageId;
  final bool isFromCache;
  final bool likeEnabled;
  final String feedColor;
  final String? fcmToken;
  final bool realtimeConnected;

  bool get isLoading => status == SocialStatus.loading;
  bool get hasError => status == SocialStatus.error;
  List<SocialUser> get allUsers => users;

  SocialUser get activeUser {
    for (final user in users) {
      if (user.id == activeUserId) {
        return user.copyWith(email: fallbackUserEmail);
      }
    }
    return SocialUser(
      id: activeUserId,
      name: fallbackUserName,
      handle: fallbackUserEmail.split('@').first,
      avatarPath: fallbackAvatarPath,
      role: 'user',
      email: fallbackUserEmail,
    );
  }

  bool isFavorite({required String userId, required String postId}) {
    return favorites.any(
      (favorite) => favorite.userId == userId && favorite.postId == postId,
    );
  }

  List<SocialPost> favoritesFor(String userId) {
    final favoritePostIds = favorites
        .where((favorite) => favorite.userId == userId)
        .map((favorite) => favorite.postId)
        .toSet();
    return posts.where((post) => favoritePostIds.contains(post.id)).toList()
      ..sort((a, b) => b.createdAtMillis.compareTo(a.createdAtMillis));
  }

  SocialState copyWith({
    SocialStatus? status,
    List<SocialUser>? users,
    List<SocialPost>? posts,
    List<SocialStory>? stories,
    List<FavoriteEntry>? favorites,
    String? activeUserId,
    String? fallbackUserName,
    String? fallbackUserEmail,
    String? fallbackAvatarPath,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? operationMessage,
    bool clearOperationMessage = false,
    int? messageId,
    bool? isFromCache,
    bool? likeEnabled,
    String? feedColor,
    String? fcmToken,
    bool clearFcmToken = false,
    bool? realtimeConnected,
  }) {
    return SocialState(
      status: status ?? this.status,
      users: users ?? this.users,
      posts: posts ?? this.posts,
      stories: stories ?? this.stories,
      favorites: favorites ?? this.favorites,
      activeUserId: activeUserId ?? this.activeUserId,
      fallbackUserName: fallbackUserName ?? this.fallbackUserName,
      fallbackUserEmail: fallbackUserEmail ?? this.fallbackUserEmail,
      fallbackAvatarPath: fallbackAvatarPath ?? this.fallbackAvatarPath,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      operationMessage: clearOperationMessage
          ? null
          : operationMessage ?? this.operationMessage,
      messageId: messageId ?? this.messageId,
      isFromCache: isFromCache ?? this.isFromCache,
      likeEnabled: likeEnabled ?? this.likeEnabled,
      feedColor: feedColor ?? this.feedColor,
      fcmToken: clearFcmToken ? null : fcmToken ?? this.fcmToken,
      realtimeConnected: realtimeConnected ?? this.realtimeConnected,
    );
  }

  @override
  List<Object?> get props => [
        status,
        users,
        posts,
        stories,
        favorites,
        activeUserId,
        fallbackUserName,
        fallbackUserEmail,
        fallbackAvatarPath,
        errorMessage,
        operationMessage,
        messageId,
        isFromCache,
        likeEnabled,
        feedColor,
        fcmToken,
        realtimeConnected,
      ];
}
