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
    this.activeUserId = 'darlene',
    this.errorMessage,
    this.operationMessage,
    this.messageId = 0,
    this.maintenanceRunning = false,
    this.maintenanceResult,
    this.maintenanceResultId = 0,
  });

  final SocialStatus status;
  final List<SocialUser> users;
  final List<SocialPost> posts;
  final List<SocialStory> stories;
  final List<FavoriteEntry> favorites;
  final String activeUserId;
  final String? errorMessage;

  final String? operationMessage;
  final int messageId;
  final bool maintenanceRunning;
  final String? maintenanceResult;
  final int maintenanceResultId;

  bool get isLoading => status == SocialStatus.loading;
  bool get hasError => status == SocialStatus.error;

  List<SocialUser> get allUsers => users;

  SocialUser get activeUser {
    if (users.isEmpty) {
      return const SocialUser(
        id: 'darlene',
        name: 'Пользователь',
        handle: 'user',
        avatarPath: '',
        role: 'user',
      );
    }
    return users.firstWhere(
      (user) => user.id == activeUserId,
      orElse: () => users.first,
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
    String? errorMessage,
    bool clearErrorMessage = false,
    String? operationMessage,
    bool clearOperationMessage = false,
    int? messageId,
    bool? maintenanceRunning,
    String? maintenanceResult,
    bool clearMaintenanceResult = false,
    int? maintenanceResultId,
  }) {
    return SocialState(
      status: status ?? this.status,
      users: users ?? this.users,
      posts: posts ?? this.posts,
      stories: stories ?? this.stories,
      favorites: favorites ?? this.favorites,
      activeUserId: activeUserId ?? this.activeUserId,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      operationMessage: clearOperationMessage
          ? null
          : operationMessage ?? this.operationMessage,
      messageId: messageId ?? this.messageId,
      maintenanceRunning: maintenanceRunning ?? this.maintenanceRunning,
      maintenanceResult: clearMaintenanceResult
          ? null
          : maintenanceResult ?? this.maintenanceResult,
      maintenanceResultId: maintenanceResultId ?? this.maintenanceResultId,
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
    errorMessage,
    operationMessage,
    messageId,
    maintenanceRunning,
    maintenanceResult,
    maintenanceResultId,
  ];
}
