class ServerModel {
  final String id;
  final String name;
  final String code;
  final String creatorUsername;
  final int memberCount;
  final int cacheCount;
  final DateTime createdAt;

  const ServerModel({
    required this.id,
    required this.name,
    required this.code,
    required this.creatorUsername,
    required this.memberCount,
    required this.cacheCount,
    required this.createdAt,
  });

  factory ServerModel.fromJson(Map<String, dynamic> j) => ServerModel(
    id:              j['_id']            as String,
    name:            j['name']           as String,
    code:            j['code']           as String? ?? '',
    creatorUsername: j['creatorUsername'] as String,
    memberCount:     (j['memberCount'] as num?)?.toInt() ?? 0,
    cacheCount:      (j['cacheCount'] as num?)?.toInt() ?? 0,
    createdAt:       DateTime.fromMillisecondsSinceEpoch(
                       (j['createdAt'] as num).toInt()),
  );

  Map<String, dynamic> toJson() => {
    '_id':            id,
    'name':           name,
    'code':           code,
    'creatorUsername': creatorUsername,
    'memberCount':    memberCount,
    'cacheCount':     cacheCount,
    'createdAt':      createdAt.millisecondsSinceEpoch,
  };
}
