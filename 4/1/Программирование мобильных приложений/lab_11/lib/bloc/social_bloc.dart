import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/firestore_social_store.dart';
import '../models/social_models.dart';
import '../services/notification_service.dart';
import '../services/presence_service.dart';
import '../services/remote_config_service.dart';
import 'social_event.dart';
import 'social_state.dart';

class SocialBloc extends Bloc<SocialEvent, SocialState> {
  SocialBloc({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.photoUrl,
    FirestoreSocialStore? store,
  })  : _store = store ?? FirestoreSocialStore(),
        super(SocialState(
          activeUserId: uid,
          fallbackUserName: displayName.isNotEmpty
              ? displayName
              : (email.split('@').first.isNotEmpty
                  ? email.split('@').first
                  : 'Пользователь'),
          fallbackUserEmail: email,
          fallbackAvatarPath: photoUrl ?? '',
        )) {
    on<SocialDataRequested>(_onDataRequested);
    on<UsersSnapshotReceived>(_onUsersReceived);
    on<PostsSnapshotReceived>(_onPostsReceived);
    on<StoriesSnapshotReceived>(_onStoriesReceived);
    on<FavoritesSnapshotReceived>(_onFavoritesReceived);
    on<FirestoreStreamFailed>(_onFirestoreStreamFailed);
    on<PostSaved>(_onPostSaved);
    on<PostDeleted>(_onPostDeleted);
    on<FavoriteToggled>(_onFavoriteToggled);
    on<StorySaved>(_onStorySaved);
    on<StoryDeleted>(_onStoryDeleted);
    on<UserProfileUpdated>(_onUserProfileUpdated);
    on<RemoteConfigChanged>(_onRemoteConfigChanged);
    on<FcmTokenChanged>(_onFcmTokenChanged);
    on<RealtimeConnectionChanged>(_onRealtimeConnectionChanged);
  }

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final FirestoreSocialStore _store;
  final RemoteConfigService _remoteConfig = RemoteConfigService();
  final PresenceService _presence = PresenceService();
  final NotificationService _notifications = NotificationService();

  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool _dataStarted = false;

  Future<void> _onDataRequested(
    SocialDataRequested event,
    Emitter<SocialState> emit,
  ) async {
    if (_dataStarted) return;
    _dataStarted = true;
    emit(state.copyWith(
      status: SocialStatus.loading,
      clearErrorMessage: true,
      activeUserId: uid,
    ));

    try {
      await _store.ensureUserProfile(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
      );

      final remoteValues = await _remoteConfig.initialize();
      emit(state.copyWith(
        likeEnabled: remoteValues.likeEnabled,
        feedColor: remoteValues.feedColor,
      ));

      _watchFirestore();
      _subscriptions.add(_remoteConfig.updates.listen((values) {
        add(RemoteConfigChanged(
          likeEnabled: values.likeEnabled,
          feedColor: values.feedColor,
        ));
      }, onError: (Object error) {
        add(FirestoreStreamFailed('Remote Config: $error'));
      }));

      await _presence.start(
        uid,
        onConnectionChanged: (connected) =>
            add(RealtimeConnectionChanged(connected)),
      );

      try {
        final token = await _notifications.initializeForUser(
          uid,
          onTokenChanged: (value) => add(FcmTokenChanged(value)),
        );
        if (token != null) emit(state.copyWith(fcmToken: token));
      } catch (error) {
        // FCM/Google Play Services не должны блокировать ленту. На WayDroid
        // этот сервис может быть недоступен, если не установлены GMS.
        emit(state.copyWith(
          operationMessage: 'Push-уведомления пока недоступны: $error',
          messageId: state.messageId + 1,
        ));
      }

      emit(state.copyWith(status: SocialStatus.success, clearErrorMessage: true));
      await FirebaseAnalytics.instance.logEvent(name: 'social_feed_opened');
    } catch (error) {
      emit(state.copyWith(
        status: SocialStatus.error,
        errorMessage: error.toString(),
      ));
      _dataStarted = false;
    }
  }


  void _watchFirestore() {
    _subscriptions.add(_store.watchUsers().listen((snapshot) {
      add(UsersSnapshotReceived(
        snapshot.docs
            .map((doc) => SocialUser.fromMap(doc.id, doc.data()))
            .toList(growable: false),
        fromCache: snapshot.metadata.isFromCache,
      ));
    }, onError: (Object error) {
      add(FirestoreStreamFailed(error.toString()));
    }));

    _subscriptions.add(_store.watchPosts().listen((snapshot) {
      add(PostsSnapshotReceived(
        snapshot.docs
            .map((doc) => SocialPost.fromMap(doc.id, doc.data()))
            .toList(growable: false),
        fromCache: snapshot.metadata.isFromCache,
      ));
    }, onError: (Object error) {
      add(FirestoreStreamFailed(error.toString()));
    }));

    _subscriptions.add(_store.watchStories().listen((snapshot) {
      add(StoriesSnapshotReceived(
        snapshot.docs
            .map((doc) => SocialStory.fromMap(doc.id, doc.data()))
            .toList(growable: false),
        fromCache: snapshot.metadata.isFromCache,
      ));
    }, onError: (Object error) {
      add(FirestoreStreamFailed(error.toString()));
    }));

    _subscriptions.add(_store.watchFavorites(uid).listen((snapshot) {
      add(FavoritesSnapshotReceived(
        snapshot.docs
            .map((doc) => FavoriteEntry.fromMap(doc.id, uid, doc.data()))
            .toList(growable: false),
        fromCache: snapshot.metadata.isFromCache,
      ));
    }, onError: (Object error) {
      add(FirestoreStreamFailed(error.toString()));
    }));
  }

  void _onUsersReceived(UsersSnapshotReceived event, Emitter<SocialState> emit) {
    emit(state.copyWith(
      users: List<SocialUser>.unmodifiable(event.users),
      isFromCache: event.fromCache,
      status: SocialStatus.success,
    ));
  }

  void _onPostsReceived(PostsSnapshotReceived event, Emitter<SocialState> emit) {
    emit(state.copyWith(
      posts: List<SocialPost>.unmodifiable(event.posts),
      isFromCache: event.fromCache,
      status: SocialStatus.success,
    ));
  }

  void _onStoriesReceived(StoriesSnapshotReceived event, Emitter<SocialState> emit) {
    emit(state.copyWith(
      stories: List<SocialStory>.unmodifiable(event.stories),
      isFromCache: event.fromCache,
      status: SocialStatus.success,
    ));
  }

  void _onFavoritesReceived(
    FavoritesSnapshotReceived event,
    Emitter<SocialState> emit,
  ) {
    emit(state.copyWith(
      favorites: List<FavoriteEntry>.unmodifiable(event.favorites),
      isFromCache: event.fromCache,
      status: SocialStatus.success,
    ));
  }

  void _onFirestoreStreamFailed(
    FirestoreStreamFailed event,
    Emitter<SocialState> emit,
  ) {
    // Ошибка потока показывается как сообщение, но уже закешированные данные
    // остаются доступны. Это важно для сценария без интернета.
    _emitMessage(emit, 'Ошибка синхронизации: ${event.message}');
  }

  Future<void> _onPostSaved(PostSaved event, Emitter<SocialState> emit) async {
    try {
      await _store.savePost(
        uid: uid,
        role: state.activeUser.role,
        post: event.post,
      );
      await FirebaseAnalytics.instance.logEvent(
        name: event.isUpdate ? 'post_updated' : 'post_created',
        parameters: {'post_id': event.post.id},
      );
      _emitMessage(
        emit,
        event.isUpdate
            ? 'Изменения публикации отправлены в Firestore.'
            : 'Публикация отправлена в Firestore.',
      );
    } catch (error) {
      _emitMessage(emit, 'Не удалось сохранить публикацию: $error');
    }
  }

  Future<void> _onPostDeleted(PostDeleted event, Emitter<SocialState> emit) async {
    try {
      final matchingPosts = state.posts.where((post) => post.id == event.postId).toList();
      if (matchingPosts.isEmpty) return;
      await _store.deletePost(
        uid: uid,
        role: state.activeUser.role,
        postId: event.postId,
        authorId: matchingPosts.first.authorId,
      );
      await FirebaseAnalytics.instance.logEvent(
        name: 'post_deleted',
        parameters: {'post_id': event.postId},
      );
      _emitMessage(emit, 'Публикация удалена из Firestore.');
    } catch (error) {
      _emitMessage(emit, 'Не удалось удалить публикацию: $error');
    }
  }

  Future<void> _onFavoriteToggled(
    FavoriteToggled event,
    Emitter<SocialState> emit,
  ) async {
    if (event.userId != uid) {
      _emitMessage(emit, 'Нельзя изменять избранное другого пользователя.');
      return;
    }
    if (!state.likeEnabled) {
      _emitMessage(emit, 'Добавление в избранное отключено настройкой Remote Config.');
      return;
    }
    try {
      await _store.toggleFavorite(
        uid: uid,
        postId: event.postId,
        remove: event.isCurrentlyFavorite,
      );
      await FirebaseAnalytics.instance.logEvent(
        name: event.isCurrentlyFavorite ? 'post_unliked' : 'post_liked',
        parameters: {'post_id': event.postId},
      );
    } catch (error) {
      _emitMessage(emit, 'Не удалось изменить избранное: $error');
    }
  }

  Future<void> _onStorySaved(StorySaved event, Emitter<SocialState> emit) async {
    try {
      await _store.saveStory(uid: uid, story: event.story);
      _emitMessage(emit, 'История сохранена в Firestore.');
    } catch (error) {
      _emitMessage(emit, 'Не удалось сохранить историю: $error');
    }
  }

  Future<void> _onStoryDeleted(StoryDeleted event, Emitter<SocialState> emit) async {
    try {
      final matchingStories = state.stories.where((item) => item.id == event.storyId).toList();
      if (matchingStories.isEmpty) return;
      final story = matchingStories.first;
      await _store.deleteStory(
        uid: uid,
        storyId: event.storyId,
        storyUserId: story.userId,
      );
      _emitMessage(emit, 'История удалена.');
    } catch (error) {
      _emitMessage(emit, 'Не удалось удалить историю: $error');
    }
  }

  Future<void> _onUserProfileUpdated(
    UserProfileUpdated event,
    Emitter<SocialState> emit,
  ) async {
    try {
      await _store.updateProfile(
        uid: uid,
        name: event.name,
        handle: event.handle,
        bio: event.bio,
      );
      await FirebaseAnalytics.instance.logEvent(name: 'profile_updated');
      _emitMessage(emit, 'Профиль обновлён.');
    } catch (error) {
      _emitMessage(emit, 'Не удалось обновить профиль: $error');
    }
  }

  void _onRemoteConfigChanged(RemoteConfigChanged event, Emitter<SocialState> emit) {
    emit(state.copyWith(
      likeEnabled: event.likeEnabled,
      feedColor: event.feedColor,
    ));
  }

  void _onFcmTokenChanged(FcmTokenChanged event, Emitter<SocialState> emit) {
    emit(state.copyWith(fcmToken: event.token));
  }

  void _onRealtimeConnectionChanged(
    RealtimeConnectionChanged event,
    Emitter<SocialState> emit,
  ) {
    emit(state.copyWith(realtimeConnected: event.connected));
  }

  void _emitMessage(Emitter<SocialState> emit, String message) {
    emit(state.copyWith(
      operationMessage: message,
      messageId: state.messageId + 1,
    ));
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _presence.stop();
    await _notifications.dispose();
    return super.close();
  }
}
