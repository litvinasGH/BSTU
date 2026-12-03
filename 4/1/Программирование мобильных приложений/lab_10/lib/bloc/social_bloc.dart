import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/hive_social_store.dart';
import '../models/social_models.dart';
import 'social_event.dart';
import 'social_state.dart';

class SocialBloc extends Bloc<SocialEvent, SocialState> {
  SocialBloc() : super(const SocialState()) {
    on<SocialDataRequested>(_onDataRequested);
    on<SocialStoreChanged>(_onStoreChanged);
    on<ActiveUserChanged>(_onActiveUserChanged);
    on<PostSaved>(_onPostSaved);
    on<PostDeleted>(_onPostDeleted);
    on<FavoriteToggled>(_onFavoriteToggled);
    on<HiveCompactionRequested>(_onHiveCompactionRequested);
    on<HiveWrongKeyTestRequested>(_onHiveWrongKeyTestRequested);
  }

  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool _isWatchingStore = false;

  Future<void> _onDataRequested(
    SocialDataRequested event,
    Emitter<SocialState> emit,
  ) async {
    emit(state.copyWith(status: SocialStatus.loading, clearErrorMessage: true));

    try {
      await HiveSocialStore.initialize();
      _watchStore();
      emit(_readHiveState(status: SocialStatus.success));
    } catch (error) {
      emit(
        state.copyWith(
          status: SocialStatus.error,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _watchStore() {
    if (_isWatchingStore) return;
    _isWatchingStore = true;

    _subscriptions.add(
      HiveSocialStore.users.watch().listen(
        (_) => add(const SocialStoreChanged()),
      ),
    );
    _subscriptions.add(
      HiveSocialStore.posts.watch().listen(
        (_) => add(const SocialStoreChanged()),
      ),
    );
    _subscriptions.add(
      HiveSocialStore.stories.watch().listen(
        (_) => add(const SocialStoreChanged()),
      ),
    );
    _subscriptions.add(
      HiveSocialStore.favorites.watch().listen(
        (_) => add(const SocialStoreChanged()),
      ),
    );
    _subscriptions.add(
      HiveSocialStore.settings.watch().listen(
        (_) => add(const SocialStoreChanged()),
      ),
    );
  }

  void _onStoreChanged(SocialStoreChanged event, Emitter<SocialState> emit) {
    if (state.status == SocialStatus.loading ||
        state.status == SocialStatus.initial ||
        state.status == SocialStatus.error) {
      return;
    }
    emit(_readHiveState(status: SocialStatus.success));
  }

  Future<void> _onActiveUserChanged(
    ActiveUserChanged event,
    Emitter<SocialState> emit,
  ) async {
    try {
      await HiveSocialStore.setActiveUser(event.userId);
      emit(_readHiveState(status: SocialStatus.success));
    } catch (error) {
      _emitMessage(emit, 'Не удалось переключить пользователя: $error');
    }
  }

  Future<void> _onPostSaved(PostSaved event, Emitter<SocialState> emit) async {
    try {
      await HiveSocialStore.savePost(actor: state.activeUser, post: event.post);
      _emitMessage(emit, 'Публикация сохранена в Hive.');
    } catch (error) {
      _emitMessage(emit, error.toString());
    }
  }

  Future<void> _onPostDeleted(
    PostDeleted event,
    Emitter<SocialState> emit,
  ) async {
    try {
      await HiveSocialStore.deletePost(
        actor: state.activeUser,
        postId: event.postId,
      );
      _emitMessage(emit, 'Публикация удалена.');
    } catch (error) {
      _emitMessage(emit, error.toString());
    }
  }

  Future<void> _onFavoriteToggled(
    FavoriteToggled event,
    Emitter<SocialState> emit,
  ) async {
    try {
      await HiveSocialStore.toggleFavorite(
        userId: event.userId,
        postId: event.postId,
      );
      emit(_readHiveState(status: SocialStatus.success));
    } catch (error) {
      _emitMessage(emit, 'Не удалось изменить избранное: $error');
    }
  }

  Future<void> _onHiveCompactionRequested(
    HiveCompactionRequested event,
    Emitter<SocialState> emit,
  ) async {
    emit(
      state.copyWith(maintenanceRunning: true, clearMaintenanceResult: true),
    );
    try {
      await HiveSocialStore.compactAllBoxes();
      _emitMaintenanceResult(emit, 'Уплотнение выполнено для всех Hive Box.');
    } catch (error) {
      _emitMaintenanceResult(emit, 'Ошибка уплотнения Hive: $error');
    }
  }

  Future<void> _onHiveWrongKeyTestRequested(
    HiveWrongKeyTestRequested event,
    Emitter<SocialState> emit,
  ) async {
    emit(
      state.copyWith(maintenanceRunning: true, clearMaintenanceResult: true),
    );
    try {
      final result = await HiveSocialStore.demonstrateWrongKey();
      _emitMaintenanceResult(emit, result);
    } catch (error) {
      _emitMaintenanceResult(emit, 'Ошибка проверки ключа: $error');
    }
  }

  void _emitMaintenanceResult(Emitter<SocialState> emit, String result) {
    final refreshed = _readHiveState(status: SocialStatus.success);
    emit(
      refreshed.copyWith(
        maintenanceRunning: false,
        maintenanceResult: result,
        maintenanceResultId: state.maintenanceResultId + 1,
        operationMessage: result,
        messageId: state.messageId + 1,
      ),
    );
  }

  SocialState _readHiveState({required SocialStatus status}) {
    final sortedUsers = HiveSocialStore.allUsers;
    return state.copyWith(
      status: status,
      users: List<SocialUser>.unmodifiable(sortedUsers),
      posts: List<SocialPost>.unmodifiable(
        HiveSocialStore.posts.values.toList(),
      ),
      stories: List<SocialStory>.unmodifiable(
        HiveSocialStore.stories.values.toList(),
      ),
      favorites: List<FavoriteEntry>.unmodifiable(
        HiveSocialStore.favorites.values.toList(),
      ),
      activeUserId: HiveSocialStore.activeUserId,
      clearErrorMessage: true,
    );
  }

  void _emitMessage(Emitter<SocialState> emit, String message) {
    final refreshed = _readHiveState(status: SocialStatus.success);
    emit(
      refreshed.copyWith(
        operationMessage: message,
        messageId: state.messageId + 1,
      ),
    );
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    return super.close();
  }
}
