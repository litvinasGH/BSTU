import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/social_models.dart';

/// Единый слой доступа к облачным сущностям.
/// Firestore хранит данные на сервере и использует локальный кеш на Android/iOS.
class FirestoreSocialStore {
  FirestoreSocialStore({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _posts =>
      _firestore.collection('posts');
  CollectionReference<Map<String, dynamic>> get _stories =>
      _firestore.collection('stories');

  Future<void> ensureUserProfile({
    required String uid,
    required String email,
    String? displayName,
    String? photoUrl,
  }) async {
    final reference = _users.doc(uid);
    final snapshot = await reference.get();
    if (!snapshot.exists) {
      final name = (displayName ?? '').trim().isNotEmpty
          ? displayName!.trim()
          : (email.split('@').first.isNotEmpty
              ? email.split('@').first
              : 'Пользователь');

      await reference.set({
        'uid': uid,
        'name': name,
        'handle': _normaliseHandle(name),
        'avatarPath': photoUrl ?? '',
        'role': 'user',
        'bio': '',
        'followers': 0,
        'following': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    // Email и FCM-токены хранятся отдельно от публичного профиля.
    // Запись выполняется и для уже существующего профиля: это покрывает
    // аккаунты, созданные до добавления приватного документа.
    await reference.collection('private').doc('account').set({
      'email': email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  String _normaliseHandle(String value) {
    final cleaned = value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_');
    return cleaned.isEmpty ? 'user' : cleaned;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchUsers() =>
      _users.orderBy('name').snapshots(includeMetadataChanges: true);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchPosts() =>
      _posts.orderBy('createdAtMillis', descending: true)
          .snapshots(includeMetadataChanges: true);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchStories() =>
      _stories.orderBy('createdAtMillis', descending: true)
          .snapshots(includeMetadataChanges: true);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchFavorites(String uid) =>
      _users.doc(uid).collection('favorites')
          .snapshots(includeMetadataChanges: true);

  Future<void> savePost({
    required String uid,
    required String role,
    required SocialPost post,
  }) async {
    final isOwner = post.authorId == uid;
    if (!isOwner && role != 'admin' && role != 'manager') {
      throw StateError('Можно изменять только собственные публикации.');
    }
    await _posts.doc(post.id).set({
      ...post.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deletePost({
    required String uid,
    required String role,
    required String postId,
    required String authorId,
  }) async {
    if (authorId != uid && role != 'admin' && role != 'manager') {
      throw StateError('Можно удалять только собственные публикации.');
    }
    // Удаление выполняется без предварительного server-read: Firestore
    // поставит запись в локальную очередь и синхронизирует её после сети.
    await _posts.doc(postId).delete();
  }

  Future<void> toggleFavorite({
    required String uid,
    required String postId,
    required bool remove,
  }) async {
    final reference = _users.doc(uid).collection('favorites').doc(postId);
    if (remove) {
      await reference.delete();
    } else {
      await reference.set({
        'postId': postId,
        'addedAtMillis': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  Future<void> saveStory({
    required String uid,
    required SocialStory story,
  }) async {
    if (story.userId != uid) {
      throw StateError('Можно создавать истории только от своего имени.');
    }
    await _stories.doc(story.id).set(story.toMap());
  }

  Future<void> deleteStory({
    required String uid,
    required String storyId,
    required String storyUserId,
  }) async {
    if (storyUserId != uid) {
      throw StateError('Можно удалять только собственные истории.');
    }
    await _stories.doc(storyId).delete();
  }

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String handle,
    required String bio,
  }) async {
    await _users.doc(uid).update({
      'name': name.trim(),
      'handle': handle.trim().replaceFirst('@', ''),
      'bio': bio.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
