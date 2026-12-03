/// Модели приложения. Хранят только данные предметной области и не зависят
/// от Hive или Firestore: сериализация выполняется в репозитории.
class SocialUser {
  const SocialUser({
    required this.id,
    required this.name,
    required this.handle,
    required this.avatarPath,
    required this.role,
    this.email = '',
    this.bio = '',
    this.followers = 0,
    this.following = 0,
  });

  final String id;
  final String name;
  final String handle;
  final String avatarPath;
  final String role;
  final String email;
  final String bio;
  final int followers;
  final int following;

  String get roleLabel => switch (role) {
        'admin' => 'Администратор',
        'manager' => 'Менеджер',
        _ => 'Пользователь',
      };

  bool get canManagePosts => role == 'admin' || role == 'manager';

  factory SocialUser.fromMap(String id, Map<String, dynamic> map) {
    return SocialUser(
      id: id,
      name: (map['name'] as String?) ?? 'Пользователь',
      handle: (map['handle'] as String?) ?? id,
      avatarPath: (map['avatarPath'] as String?) ?? '',
      role: (map['role'] as String?) ?? 'user',
      email: (map['email'] as String?) ?? '',
      bio: (map['bio'] as String?) ?? '',
      followers: (map['followers'] as num?)?.toInt() ?? 0,
      following: (map['following'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': id,
        'name': name,
        'handle': handle,
        'avatarPath': avatarPath,
        'role': role,
        'bio': bio,
        'followers': followers,
        'following': following,
      };

  SocialUser copyWith({
    String? name,
    String? handle,
    String? avatarPath,
    String? role,
    String? email,
    String? bio,
    int? followers,
    int? following,
  }) {
    return SocialUser(
      id: id,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      avatarPath: avatarPath ?? this.avatarPath,
      role: role ?? this.role,
      email: email ?? this.email,
      bio: bio ?? this.bio,
      followers: followers ?? this.followers,
      following: following ?? this.following,
    );
  }
}

class SocialPost {
  const SocialPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.avatarPath,
    required this.createdAtMillis,
    required this.subgroup,
    required this.text,
    required this.imagePaths,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String avatarPath;
  final int createdAtMillis;
  final String subgroup;
  final String text;
  final List<String> imagePaths;

  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(createdAtMillis);

  factory SocialPost.fromMap(String id, Map<String, dynamic> map) {
    return SocialPost(
      id: id,
      authorId: (map['authorId'] as String?) ?? '',
      authorName: (map['authorName'] as String?) ?? 'Пользователь',
      avatarPath: (map['avatarPath'] as String?) ?? '',
      createdAtMillis: (map['createdAtMillis'] as num?)?.toInt() ?? 0,
      subgroup: (map['subgroup'] as String?) ?? '',
      text: (map['text'] as String?) ?? '',
      imagePaths: (map['imagePaths'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const <String>[],
    );
  }

  Map<String, dynamic> toMap() => {
        'authorId': authorId,
        'authorName': authorName,
        'avatarPath': avatarPath,
        'createdAtMillis': createdAtMillis,
        'subgroup': subgroup,
        'text': text,
        'imagePaths': imagePaths,
      };

  SocialPost copyWith({
    String? authorId,
    String? authorName,
    String? avatarPath,
    int? createdAtMillis,
    String? subgroup,
    String? text,
    List<String>? imagePaths,
  }) {
    return SocialPost(
      id: id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      avatarPath: avatarPath ?? this.avatarPath,
      createdAtMillis: createdAtMillis ?? this.createdAtMillis,
      subgroup: subgroup ?? this.subgroup,
      text: text ?? this.text,
      imagePaths: imagePaths ?? this.imagePaths,
    );
  }
}

class SocialStory {
  const SocialStory({
    required this.id,
    required this.userId,
    required this.userName,
    required this.avatarPath,
    required this.imagePath,
    required this.createdAtMillis,
  });

  final String id;
  final String userId;
  final String userName;
  final String avatarPath;
  final String imagePath;
  final int createdAtMillis;

  factory SocialStory.fromMap(String id, Map<String, dynamic> map) {
    return SocialStory(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      userName: (map['userName'] as String?) ?? 'Пользователь',
      avatarPath: (map['avatarPath'] as String?) ?? '',
      imagePath: (map['imagePath'] as String?) ?? '',
      createdAtMillis: (map['createdAtMillis'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'userName': userName,
        'avatarPath': avatarPath,
        'imagePath': imagePath,
        'createdAtMillis': createdAtMillis,
      };
}

class FavoriteEntry {
  const FavoriteEntry({
    required this.id,
    required this.userId,
    required this.postId,
    required this.addedAtMillis,
  });

  final String id;
  final String userId;
  final String postId;
  final int addedAtMillis;

  factory FavoriteEntry.fromMap(
    String id,
    String userId,
    Map<String, dynamic> map,
  ) {
    return FavoriteEntry(
      id: id,
      userId: userId,
      postId: (map['postId'] as String?) ?? id,
      addedAtMillis: (map['addedAtMillis'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'postId': postId,
        'addedAtMillis': addedAtMillis,
      };
}
