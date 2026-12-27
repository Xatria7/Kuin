class Profile {
  final int id;
  final String name;
  final int avatarIndex;
  final DateTime createdAt;

  const Profile({
    required this.id,
    required this.name,
    required this.avatarIndex,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id == 0 ? null : id,
      'name': name,
      'avatar_index': avatarIndex,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as int,
      name: map['name'] as String,
      avatarIndex: map['avatar_index'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Profile copyWith({
    int? id,
    String? name,
    int? avatarIndex,
    DateTime? createdAt,
  }) {
    return Profile(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
