class UserModel {
  final String id;
  final String username;
  final bool isAdmin;
  final int dropsCount;
  final int claimsCount;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.username,
    this.isAdmin = false,
    this.dropsCount = 0,
    this.claimsCount = 0,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id:          j['_id']            as String,
    username:    j['username']       as String,
    isAdmin:     (j['isAdmin'] as bool?) ?? false,
    dropsCount:  (j['dropsCount'] as num?)?.toInt() ?? 0,
    claimsCount: (j['claimsCount'] as num?)?.toInt() ?? 0,
    createdAt:   DateTime.fromMillisecondsSinceEpoch(
                   (j['createdAt'] as num).toInt()),
  );

  Map<String, dynamic> toJson() => {
    'username': username,
    'isAdmin': isAdmin,
  };
}
